package com.vossken.biolock

import android.annotation.TargetApi
import android.app.Activity
import android.hardware.biometrics.BiometricManager.Authenticators.BIOMETRIC_STRONG
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import javax.crypto.Cipher
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlinx.coroutines.suspendCancellableCoroutine

/**
 * The system BiometricPrompt (framework API, Android 11+) around one Keystore operation:
 * strong biometrics only, no device credential, a "Use master password" / "Cancel" negative
 * button. Returns the cipher the prompt authorised. Errors map to [BiolockError]; a single
 * unrecognised finger keeps the prompt open (the system counts attempts and locks out).
 */
@TargetApi(Build.VERSION_CODES.R)
object Prompt {
    suspend fun authorise(activity: Activity, prompt: PromptMessage, cipher: Cipher): Cipher =
        suspendCancellableCoroutine { cont ->
            val signal = CancellationSignal()
            cont.invokeOnCancellation { signal.cancel() }
            val executor = activity.mainExecutor
            fun fail(error: BiolockError) {
                if (cont.isActive) cont.resumeWithException(BiolockFailure(error))
            }
            val dialog = BiometricPrompt.Builder(activity)
                .setTitle(prompt.title)
                .setSubtitle(prompt.subtitle)
                .setAllowedAuthenticators(BIOMETRIC_STRONG)
                .setConfirmationRequired(false)
                .setNegativeButton(prompt.cancel, executor) { _, _ -> fail(BiolockError.cancelled) }
                .build()
            dialog.authenticate(
                BiometricPrompt.CryptoObject(cipher),
                signal,
                executor,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                        val authorised = result.cryptoObject?.cipher
                        if (authorised == null) {
                            fail(BiolockError.unknown)
                        } else if (cont.isActive) {
                            cont.resume(authorised)
                        }
                    }

                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) =
                        fail(errorOf(errorCode))
                },
            )
        }

    fun errorOf(code: Int): BiolockError = when (code) {
        BiometricPrompt.BIOMETRIC_ERROR_CANCELED,
        BiometricPrompt.BIOMETRIC_ERROR_USER_CANCELED,
        BiometricPrompt.BIOMETRIC_ERROR_TIMEOUT,
        -> BiolockError.cancelled

        BiometricPrompt.BIOMETRIC_ERROR_LOCKOUT,
        BiometricPrompt.BIOMETRIC_ERROR_LOCKOUT_PERMANENT,
        -> BiolockError.lockout

        BiometricPrompt.BIOMETRIC_ERROR_NO_BIOMETRICS -> BiolockError.notEnrolled

        BiometricPrompt.BIOMETRIC_ERROR_HW_UNAVAILABLE,
        BiometricPrompt.BIOMETRIC_ERROR_HW_NOT_PRESENT,
        BiometricPrompt.BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED,
        -> BiolockError.unavailable

        else -> BiolockError.unknown
    }
}
