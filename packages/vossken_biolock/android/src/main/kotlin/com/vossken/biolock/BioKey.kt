package com.vossken.biolock

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.security.keystore.StrongBoxUnavailableException
import android.annotation.TargetApi
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * The AES-256-GCM key in Android Keystore, one per account. Every use needs a
 * fresh strong biometric check, with no device credential as a fallback, and
 * enrolling a new biometric destroys the key.
 */
@TargetApi(Build.VERSION_CODES.R)
object BioKey {
    private const val PROVIDER = "AndroidKeyStore"
    private const val TRANSFORMATION = "AES/GCM/NoPadding"

    fun alias(account: String) = "com.vossken.app.bio-unlock.v1.$account"

    private fun keyStore(): KeyStore = KeyStore.getInstance(PROVIDER).apply { load(null) }

    @Synchronized
    fun delete(account: String) {
        val ks = keyStore()
        if (ks.containsAlias(alias(account))) ks.deleteEntry(alias(account))
    }

    /** A new key (replacing any old one) and a cipher for sealing, to be authorised by the prompt. */
    @Synchronized
    fun newEncryptCipher(account: String): Cipher {
        delete(account)
        val key = try {
            generate(account, strongBox = true)
        } catch (_: StrongBoxUnavailableException) {
            generate(account, strongBox = false)
        }
        return Cipher.getInstance(TRANSFORMATION).apply { init(Cipher.ENCRYPT_MODE, key) }
    }

    /**
     * A cipher for opening a blob with [iv], to be authorised by the prompt. The key is gone or
     * permanently invalidated (biometrics changed) → `invalidated`.
     */
    @Synchronized
    fun decryptCipher(account: String, iv: ByteArray): Cipher {
        val key = keyStore().getKey(alias(account), null) as? SecretKey
            ?: throw BiolockFailure(BiolockError.invalidated)
        return try {
            Cipher.getInstance(TRANSFORMATION).apply {
                init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(BlobStore.TAG_BITS, iv))
            }
        } catch (e: KeyPermanentlyInvalidatedException) {
            throw BiolockFailure(BiolockError.invalidated, e)
        }
    }

    private fun generate(account: String, strongBox: Boolean): SecretKey {
        val spec = KeyGenParameterSpec.Builder(
            alias(account),
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setKeySize(256)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setRandomizedEncryptionRequired(true)
            .setUserAuthenticationRequired(true)
            .setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
            .setInvalidatedByBiometricEnrollment(true)
            .setIsStrongBoxBacked(strongBox)
            .build()
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER)
            .apply { init(spec) }
            .generateKey()
    }
}
