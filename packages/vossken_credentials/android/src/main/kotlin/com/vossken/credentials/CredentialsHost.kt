package com.vossken.credentials

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Typeface
import java.io.File

/**
 * What the sheets need from the app. The app names its implementation,
 * which has a constructor without arguments, in its manifest:
 *
 *     <meta-data android:name="com.vossken.credentials.HOST"
 *                android:value="com.example.Host" />
 *
 * Every method may throw. The sheet then ends without an answer.
 */
interface CredentialsHost {
    /** The folder with `vossken.vault`. */
    fun vaultDirectory(context: Context): File

    /** The stored Secret Key as text bytes, or null. The caller zeroes it. */
    fun readSecretKey(context: Context): ByteArray?

    fun biometricEnabled(context: Context): Boolean

    /** Asks for biometrics and calls [done] once, on the main thread. */
    fun biometricUnlock(
        activity: Activity,
        binding: String,
        texts: BiometricTexts,
        done: (BiometricOutcome) -> Unit,
    )

    /** Turns biometric unlock off. */
    fun biometricDelete(context: Context)

    /** The app's font in [weight] (400, 500 or 600), or null for the system's. */
    fun font(context: Context, weight: Int): Typeface?
}

data class BiometricTexts(val title: String, val cancel: String)

sealed interface BiometricOutcome {
    /** The receiver zeroes [masterKey]. */
    class Unlocked(val masterKey: ByteArray) : BiometricOutcome

    /** The user cancelled or wants to use the master password. */
    data object Cancelled : BiometricOutcome
    data object Lockout : BiometricOutcome

    /** The stored key can't be used any more, for example after a new fingerprint. */
    data object Changed : BiometricOutcome
    data object Failed : BiometricOutcome
}

internal object HostLoader {
    private const val META_DATA = "com.vossken.credentials.HOST"

    @Volatile
    private var cached: CredentialsHost? = null

    fun load(context: Context): CredentialsHost? = cached ?: try {
        val info = context.packageManager
            .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
        val name = info.metaData?.getString(META_DATA)
        val host = name?.let { Class.forName(it, true, context.classLoader) }
            ?.getDeclaredConstructor()?.newInstance() as? CredentialsHost
        host.also { cached = it }
    } catch (_: Exception) {
        null
    } catch (_: LinkageError) {
        null
    }

    fun hasVault(context: Context): Boolean = try {
        load(context)?.vaultDirectory(context)?.resolve(VaultSession.FILE_NAME)?.isFile == true
    } catch (_: Exception) {
        false
    }
}
