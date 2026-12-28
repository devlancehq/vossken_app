package com.vossken.biolock

import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.security.GeneralSecurityException
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher

/** Why a call failed; the name is the FlutterError code (BiolockErrorCode in Dart). */
enum class BiolockError {
    unavailable, notEnrolled, cancelled, lockout, invalidated, tampered, notEnabled, unknown
}

class BiolockFailure(val error: BiolockError, cause: Throwable? = null) :
    Exception(error.name, cause)

/**
 * The wrapped secret in app-private storage. It has no Android classes, so the
 * format is tested with a software key.
 *
 * File: `[version][12-byte IV][ciphertext + 16-byte tag]`. The account and the
 * binding are authenticated, so a file never opens for another one. Anything
 * that doesn't open is `tampered`.
 */
class BlobStore(private val dir: File) {
    companion object {
        const val VERSION: Byte = 1
        const val IV_LENGTH = 12
        const val TAG_BITS = 128
        const val MAX_SECRET_LENGTH = 64
        private val ACCOUNT = Regex("^[a-z0-9_-]{1,64}$")

        fun aad(account: String, binding: String) =
            "vossken/bio-unlock/v1|$account|$binding".toByteArray(Charsets.UTF_8)
    }

    class Sealed(val iv: ByteArray, val body: ByteArray)

    private fun file(account: String): File {
        if (!ACCOUNT.matches(account)) throw BiolockFailure(BiolockError.unknown)
        return File(dir, "$account.bin")
    }

    fun exists(account: String) = file(account).isFile

    /** The stored blob, split. No file → `notEnabled`; wrong shape → `tampered`. */
    fun read(account: String): Sealed {
        val f = file(account)
        if (!f.isFile) throw BiolockFailure(BiolockError.notEnabled)
        val bytes = try {
            f.readBytes()
        } catch (e: IOException) {
            throw BiolockFailure(BiolockError.unknown, e)
        }
        if (bytes.size < 1 + IV_LENGTH + TAG_BITS / 8 + 1 || bytes[0] != VERSION) {
            throw BiolockFailure(BiolockError.tampered)
        }
        return Sealed(
            bytes.copyOfRange(1, 1 + IV_LENGTH),
            bytes.copyOfRange(1 + IV_LENGTH, bytes.size),
        )
    }

    /** Seals [secret] with [cipher] (ENCRYPT mode, authorised) and stores it. Zeroes [secret]. */
    fun seal(cipher: Cipher, account: String, binding: String, secret: ByteArray) {
        var sealed: ByteArray? = null
        try {
            if (secret.isEmpty() || secret.size > MAX_SECRET_LENGTH) {
                throw BiolockFailure(BiolockError.unknown)
            }
            val target = file(account)
            val iv = cipher.iv
            if (iv == null || iv.size != IV_LENGTH) throw BiolockFailure(BiolockError.unknown)
            cipher.updateAAD(aad(account, binding))
            val ct = cipher.doFinal(secret)
            sealed = ByteBuffer.allocate(1 + IV_LENGTH + ct.size).put(VERSION).put(iv).put(ct).array()
            writeAtomically(target, sealed)
        } catch (e: BiolockFailure) {
            throw e
        } catch (e: GeneralSecurityException) {
            throw BiolockFailure(BiolockError.unknown, e)
        } catch (e: IOException) {
            throw BiolockFailure(BiolockError.unknown, e)
        } finally {
            secret.fill(0)
            sealed?.fill(0)
        }
    }

    /** Opens [sealed] with [cipher] (DECRYPT mode with its IV, authorised). Doesn't open → `tampered`. */
    fun open(cipher: Cipher, account: String, binding: String, sealed: Sealed): ByteArray {
        try {
            cipher.updateAAD(aad(account, binding))
            val out = cipher.doFinal(sealed.body)
            if (out.isEmpty() || out.size > MAX_SECRET_LENGTH) {
                out.fill(0)
                throw BiolockFailure(BiolockError.tampered)
            }
            return out
        } catch (e: BiolockFailure) {
            throw e
        } catch (e: AEADBadTagException) {
            throw BiolockFailure(BiolockError.tampered, e)
        } catch (e: GeneralSecurityException) {
            throw BiolockFailure(BiolockError.tampered, e)
        } finally {
            sealed.body.fill(0)
        }
    }

    /** Deletes the blob. No error if none. */
    fun delete(account: String) {
        val f = file(account)
        if (f.exists() && !f.delete()) throw BiolockFailure(BiolockError.unknown)
    }

    private fun writeAtomically(target: File, bytes: ByteArray) {
        if (!dir.isDirectory && !dir.mkdirs()) throw IOException("mkdirs")
        val tmp = File(dir, "${target.name}.tmp")
        try {
            FileOutputStream(tmp).use { out ->
                out.write(bytes)
                out.fd.sync()
            }
            if (!tmp.renameTo(target)) throw IOException("rename")
        } finally {
            if (tmp.exists()) tmp.delete()
        }
    }
}
