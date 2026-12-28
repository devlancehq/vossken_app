package com.vossken.credentials

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.credentials.providerevents.ProviderEventsManager
import androidx.credentials.providerevents.exception.ImportCredentialsCancellationException
import androidx.credentials.providerevents.exception.ImportCredentialsNoExportOptionException
import androidx.credentials.providerevents.transfer.CredentialTypes
import androidx.credentials.providerevents.transfer.ImportCredentialsRequest
import java.io.File

/**
 * Asks another app for its passwords and passkeys. The system shows the apps
 * that can send them, and the user chooses one.
 */
internal object CredentialReceiver {
    private const val PLAY_SERVICES = "com.google.android.gms"

    /** Where the transfer library keeps the data while it is on its way. */
    private const val TRANSFER_FOLDER = "import_export_temp"

    private val types = setOf(
        CredentialTypes.CREDENTIAL_TYPE_BASIC_AUTH,
        CredentialTypes.CREDENTIAL_TYPE_PUBLIC_KEY,
        CredentialTypes.CREDENTIAL_TYPE_TOTP,
        CredentialTypes.CREDENTIAL_TYPE_NOTE,
        CredentialTypes.CREDENTIAL_TYPE_CREDIT_CARD,
        CredentialTypes.CREDENTIAL_TYPE_CUSTOM_FIELDS,
        CredentialTypes.CREDENTIAL_TYPE_SSH_KEY,
    )

    /** The transfer needs Android 8 and Google Play services. */
    fun isAvailable(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            context.packageManager.getApplicationInfo(PLAY_SERVICES, 0).enabled
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    /** Null if the user cancelled. */
    suspend fun receive(activity: Activity): ReceivedMessage? {
        try {
            val received = ProviderEventsManager.create(activity)
                .importCredentials(activity, ImportCredentialsRequest(types, emptySet()))
            return ReceivedMessage(
                data = received.response.responseJson.toByteArray(),
                sender = appName(activity, received.callingAppInfo.packageName),
            )
        } catch (e: Exception) {
            val code = errorCode(e) ?: return null
            throw FlutterError(code)
        } finally {
            clear(activity)
        }
    }

    /** Deletes what an interrupted transfer left behind. */
    fun clear(context: Context) {
        File(context.cacheDir, TRANSFER_FOLDER).deleteRecursively()
    }

    /** Null if the user cancelled. */
    fun errorCode(error: Exception): String? = when (error) {
        is ImportCredentialsCancellationException -> null
        is ImportCredentialsNoExportOptionException -> "noSender"
        else -> "unavailable"
    }

    private fun appName(context: Context, packageName: String): String? = try {
        val packages = context.packageManager
        packages.getApplicationLabel(packages.getApplicationInfo(packageName, 0)).toString()
    } catch (_: PackageManager.NameNotFoundException) {
        null
    }
}
