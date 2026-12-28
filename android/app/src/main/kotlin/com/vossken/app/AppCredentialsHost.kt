package com.vossken.app

import android.app.Activity
import android.content.Context
import android.graphics.Typeface
import android.os.Build
import com.vossken.biolock.BioKey
import com.vossken.biolock.BiolockError
import com.vossken.biolock.BiolockFailure
import com.vossken.biolock.BlobStore
import com.vossken.biolock.Prompt
import com.vossken.biolock.PromptMessage
import com.vossken.credentials.BiometricOutcome
import com.vossken.credentials.BiometricTexts
import com.vossken.credentials.CredentialsHost
import com.vossken.keystore.AndroidKeystoreKey
import com.vossken.keystore.WrappedSecretStore
import java.io.File
import kotlin.coroutines.Continuation
import kotlin.coroutines.EmptyCoroutineContext
import kotlin.coroutines.startCoroutine

/**
 * Gives the passkey sheets the vault, the Secret Key and biometric unlock. The
 * paths and the account have to be the ones that the app itself uses.
 */
class AppCredentialsHost : CredentialsHost {
    private fun blobs(context: Context) =
        BlobStore(File(context.noBackupFilesDir, "vossken-biolock"))

    override fun vaultDirectory(context: Context) = File(context.filesDir, "vault")

    override fun readSecretKey(context: Context): ByteArray? =
        WrappedSecretStore(File(context.noBackupFilesDir, "vossken-keystore")) { create ->
            AndroidKeystoreKey.get(create)
        }.read(ACCOUNT)

    override fun biometricEnabled(context: Context) =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && blobs(context).exists(ACCOUNT)

    override fun biometricUnlock(
        activity: Activity,
        binding: String,
        texts: BiometricTexts,
        done: (BiometricOutcome) -> Unit,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return done(BiometricOutcome.Failed)
        val store = blobs(activity)
        val message = PromptMessage(
            title = texts.title,
            subtitle = "",
            reason = texts.title,
            cancel = texts.cancel,
            fallback = texts.cancel,
        )
        val open: suspend () -> ByteArray = {
            val sealed = store.read(ACCOUNT)
            val cipher = BioKey.decryptCipher(ACCOUNT, sealed.iv)
            store.open(Prompt.authorise(activity, message, cipher), ACCOUNT, binding, sealed)
        }
        open.startCoroutine(
            Continuation(EmptyCoroutineContext) { result ->
                val outcome = result.fold(BiometricOutcome::Unlocked, ::outcomeOf)
                activity.runOnUiThread { done(outcome) }
            },
        )
    }

    private fun outcomeOf(error: Throwable): BiometricOutcome =
        when ((error as? BiolockFailure)?.error) {
            BiolockError.cancelled -> BiometricOutcome.Cancelled
            BiolockError.lockout -> BiometricOutcome.Lockout
            BiolockError.invalidated, BiolockError.tampered -> BiometricOutcome.Changed
            else -> BiometricOutcome.Failed
        }

    override fun biometricDelete(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) runCatching { BioKey.delete(ACCOUNT) }
        runCatching { blobs(context).delete(ACCOUNT) }
    }

    override fun font(context: Context, weight: Int): Typeface? {
        val name = when (weight) {
            400 -> "Regular"
            500 -> "Medium"
            600 -> "SemiBold"
            else -> return null
        }
        return Typeface.createFromAsset(
            context.assets,
            "flutter_assets/assets/fonts/Geist-$name.ttf",
        )
    }

    private companion object {
        const val ACCOUNT = "vault"
    }
}
