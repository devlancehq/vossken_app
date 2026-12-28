package com.vossken.credentials

import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.os.CancellationSignal
import android.os.OutcomeReceiver
import androidx.annotation.RequiresApi
import androidx.credentials.exceptions.ClearCredentialException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.provider.BeginCreateCredentialRequest
import androidx.credentials.provider.BeginCreateCredentialResponse
import androidx.credentials.provider.BeginCreatePasswordCredentialRequest
import androidx.credentials.provider.BeginCreatePublicKeyCredentialRequest
import androidx.credentials.provider.BeginGetCredentialRequest
import androidx.credentials.provider.BeginGetCredentialResponse
import androidx.credentials.provider.BeginGetPasswordOption
import androidx.credentials.provider.BeginGetPublicKeyCredentialOption
import androidx.credentials.provider.CallingAppInfo
import androidx.credentials.provider.CreateEntry
import androidx.credentials.provider.CredentialProviderService
import androidx.credentials.provider.PasswordCredentialEntry
import androidx.credentials.provider.ProviderClearCredentialStateRequest
import androidx.credentials.provider.PublicKeyCredentialEntry

/**
 * Offers Vossken when a website or app asks for a passkey or a password. The vault counts as
 * locked here, so the entries say nothing about what is in it.
 */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
class PasskeyProviderService : CredentialProviderService() {
    private fun canServe(caller: CallingAppInfo?) =
        caller != null && Callers.of(this, caller) != null && HostLoader.hasVault(this)

    override fun onBeginGetCredentialRequest(
        request: BeginGetCredentialRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<BeginGetCredentialResponse, GetCredentialException>,
    ) {
        if (!canServe(request.callingAppInfo)) return callback.onResult(BeginGetCredentialResponse())
        val options = request.beginGetCredentialOptions
        val passkey = options.filterIsInstance<BeginGetPublicKeyCredentialOption>().firstOrNull()?.let {
            PublicKeyCredentialEntry.Builder(
                this,
                getString(R.string.vossken_entry_sign_in),
                sheet(PasskeyGetActivity::class.java),
                it,
            ).setDisplayName(getString(R.string.vossken_unlock_title)).build()
        }
        val password = options.filterIsInstance<BeginGetPasswordOption>().firstOrNull()?.let {
            PasswordCredentialEntry.Builder(
                this,
                getString(R.string.vossken_entry_password),
                sheet(PasswordGetActivity::class.java),
                it,
            ).setDisplayName(getString(R.string.vossken_unlock_title)).build()
        }
        callback.onResult(BeginGetCredentialResponse(credentialEntries = listOfNotNull(passkey, password)))
    }

    override fun onBeginCreateCredentialRequest(
        request: BeginCreateCredentialRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<BeginCreateCredentialResponse, CreateCredentialException>,
    ) {
        val activity = when (request) {
            is BeginCreatePublicKeyCredentialRequest -> PasskeyCreateActivity::class.java
            is BeginCreatePasswordCredentialRequest -> PasswordCreateActivity::class.java
            else -> null
        }
        if (activity == null || !canServe(request.callingAppInfo)) {
            return callback.onResult(BeginCreateCredentialResponse())
        }
        val entry = CreateEntry.Builder(
            getString(R.string.vossken_app_name),
            sheet(activity),
        ).setDescription(getString(R.string.vossken_entry_save)).build()
        callback.onResult(BeginCreateCredentialResponse(createEntries = listOf(entry)))
    }

    override fun onClearCredentialStateRequest(
        request: ProviderClearCredentialStateRequest,
        cancellationSignal: CancellationSignal,
        callback: OutcomeReceiver<Void?, ClearCredentialException>,
    ) = callback.onResult(null)

    /** Mutable, because the system adds the request to it. */
    private fun sheet(activity: Class<out Activity>): PendingIntent = PendingIntent.getActivity(
        this,
        0,
        Intent(this, activity),
        PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
}
