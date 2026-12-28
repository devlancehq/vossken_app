package com.vossken.keystore

import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.security.GeneralSecurityException
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Why a call failed; the name is the FlutterError code (KeystoreErrorCode in Dart). */
enum class KeystoreError { unavailable, accessDenied, corrupted, keyUnusable, unknown }

class KeystoreFailure(val error: KeystoreError, cause: Throwable? = null) :
    Exception(error.name, cause)

/**
 * Secrets wrapped with AES-256-GCM in app-private storage. It has no Android
 * classes, so the format is tested with a software key.
 *
 * File: `[version][12-byte IV][ciphertext + 16-byte tag]`. The account is
 * authenticated, so a file never opens for another one. [key] returns the
 * wrapping key, and creates it only when asked to.
 */
class WrappedSecretStore(
    private val dir: File,
    private val key: (create: Boolean) -> SecretKey?,
) {
    companion object {
        const val VERSION: Byte = 1
        const val IV_LENGTH = 12
        const val TAG_BITS = 128
        const val MAX_VALUE_LENGTH = 256
        private val ACCOUNT = Regex("^[a-z0-9_-]{1,64}$")

        fun aad(account: String) = "vossken/secret-key/v1|$account".toByteArray(Charsets.UTF_8)
    }

    private fun file(account: String): File {
        if (!ACCOUNT.matches(account)) throw KeystoreFailure(KeystoreError.unknown)
        return File(dir, "$account.bin")
    }

    /** Saves or replaces the value. [value] is zeroed when the call ends. */
    fun save(account: String, value: ByteArray) {
        var sealed: ByteArray? = null
        try {
            if (value.isEmpty() || value.size > MAX_VALUE_LENGTH) {
                throw KeystoreFailure(KeystoreError.unknown)
            }
            val target = file(account)
            val k = key(true) ?: throw KeystoreFailure(KeystoreError.unavailable)
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, k) // the provider picks a random IV
            val iv = cipher.iv
            if (iv == null || iv.size != IV_LENGTH) throw KeystoreFailure(KeystoreError.unknown)
            cipher.updateAAD(aad(account))
            val ct = cipher.doFinal(value)
            sealed = ByteBuffer.allocate(1 + IV_LENGTH + ct.size)
                .put(VERSION).put(iv).put(ct).array()
            writeAtomically(target, sealed)
        } catch (e: KeystoreFailure) {
            throw e
        } catch (e: GeneralSecurityException) {
            throw KeystoreFailure(KeystoreError.unavailable, e)
        } catch (e: IOException) {
            throw KeystoreFailure(KeystoreError.unknown, e)
        } finally {
            value.fill(0)
            sealed?.fill(0)
        }
    }

    /** The stored value, or `null` if none. The caller zeroes the result after use. */
    fun read(account: String): ByteArray? {
        val f = file(account)
        if (!f.exists()) return null
        val sealed = try {
            f.readBytes()
        } catch (e: IOException) {
            throw KeystoreFailure(KeystoreError.unknown, e)
        }
        try {
            if (sealed.size < 1 + IV_LENGTH + TAG_BITS / 8 + 1 || sealed[0] != VERSION) {
                throw KeystoreFailure(KeystoreError.corrupted)
            }
            // A wrapped file without its key can never be opened again: ask for the Secret Key.
            val k = key(false) ?: throw KeystoreFailure(KeystoreError.keyUnusable)
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.DECRYPT_MODE,
                k,
                GCMParameterSpec(TAG_BITS, sealed, 1, IV_LENGTH),
            )
            cipher.updateAAD(aad(account))
            val out = cipher.doFinal(sealed, 1 + IV_LENGTH, sealed.size - 1 - IV_LENGTH)
            if (out.size > MAX_VALUE_LENGTH) {
                out.fill(0)
                throw KeystoreFailure(KeystoreError.corrupted)
            }
            return out
        } catch (e: KeystoreFailure) {
            throw e
        } catch (e: AEADBadTagException) {
            // Tampered, moved to another account, or wrapped with another key.
            throw KeystoreFailure(KeystoreError.keyUnusable, e)
        } catch (e: GeneralSecurityException) {
            // Includes KeyPermanentlyInvalidatedException: the key is gone for good.
            throw KeystoreFailure(KeystoreError.keyUnusable, e)
        } finally {
            sealed.fill(0)
        }
    }

    /** Deletes the value. No error if none is stored. Returns whether any account is left. */
    fun delete(account: String): Boolean {
        val f = file(account)
        if (f.exists() && !f.delete()) throw KeystoreFailure(KeystoreError.unknown)
        return dir.listFiles { x -> x.name.endsWith(".bin") }?.isNotEmpty() == true
    }

    fun deleteAll() {
        val files = dir.listFiles() ?: return
        if (files.any { !it.delete() }) throw KeystoreFailure(KeystoreError.unknown)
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
