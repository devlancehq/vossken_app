package com.vossken.credentials

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.credentials.CredentialManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.autofill.AutofillService
import android.view.autofill.AutofillManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

/**
 * Reads whether the user chose this app as provider and opens the settings
 * for it. Only services that this build declares count as supported.
 */
class VosskenCredentialsPlugin : FlutterPlugin, ActivityAware, CredentialsHostApi {
    private var context: Context? = null
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        CredentialReceiver.clear(binding.applicationContext)
        CredentialsHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        CredentialsHostApi.setUp(binding.binaryMessenger, null)
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override suspend fun status(): StatusMessage {
        val ctx = context ?: throw unavailable()
        val autofill = autofillService(ctx)
        val provider = credentialProvider(ctx)
        val autofillOn = autofill != null && isAutofillEnabled(ctx)
        val providerOn = provider != null && isProviderEnabled(ctx, provider)
        return StatusMessage(
            supported = autofill != null || provider != null,
            passwordsEnabled = autofillOn,
            passkeysEnabled = providerOn,
            passkeysSupported = provider != null,
            outdatedSystem = Build.VERSION.RELEASE.takeIf {
                Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE
            },
        )
    }

    override suspend fun openSystemSettings() {
        val ctx = activity ?: context ?: throw unavailable()
        val app = Uri.parse("package:${ctx.packageName}")
        val screens = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
                credentialProvider(ctx) != null
            ) {
                add(Intent(Settings.ACTION_CREDENTIAL_PROVIDER).setData(app))
            }
            if (autofillService(ctx) != null) {
                add(Intent(Settings.ACTION_REQUEST_SET_AUTOFILL_SERVICE).setData(app))
            }
            if (isNotEmpty()) add(Intent(Settings.ACTION_SETTINGS))
        }
        for (screen in screens) {
            if (ctx !is Activity) screen.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                ctx.startActivity(screen)
                return
            } catch (_: Exception) {
                // Not every device has every screen: try the next one.
            }
        }
        throw unavailable()
    }

    /** Android has no such list: it asks the services themselves. */
    override suspend fun shareAccounts(accounts: ByteArray): Unit = throw unavailable()

    override suspend fun forgetAccounts() = Unit

    override fun canReceive(): Boolean = context?.let(CredentialReceiver::isAvailable) == true

    override fun systemVersion(): String = Build.VERSION.RELEASE

    override fun hasOffer(): Boolean = false

    override suspend fun receive(): ReceivedMessage? =
        CredentialReceiver.receive(activity ?: throw unavailable())

    private fun autofillService(ctx: Context): ComponentName? =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) null
        else ownService(ctx, AutofillService.SERVICE_INTERFACE)

    private fun credentialProvider(ctx: Context): ComponentName? =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) null
        else ownService(ctx, "android.service.credentials.CredentialProviderService")

    /** This app's enabled service for [action], if the build has one. */
    private fun ownService(ctx: Context, action: String): ComponentName? =
        ctx.packageManager
            .queryIntentServices(Intent(action).setPackage(ctx.packageName), 0)
            .firstOrNull()
            ?.serviceInfo
            ?.let { ComponentName(it.packageName, it.name) }

    private fun isAutofillEnabled(ctx: Context): Boolean = try {
        ctx.getSystemService(AutofillManager::class.java)?.hasEnabledAutofillServices() == true
    } catch (_: Exception) {
        false
    }

    private fun isProviderEnabled(ctx: Context, service: ComponentName): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE && try {
            ctx.getSystemService(CredentialManager::class.java)
                ?.isEnabledCredentialProviderService(service) == true
        } catch (_: Exception) {
            false
        }

    private fun unavailable() = FlutterError("unavailable")
}
