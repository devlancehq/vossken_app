package com.vossken.credentials

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.CancellationSignal
import android.os.SystemClock
import android.service.autofill.AutofillService
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.SaveCallback
import android.service.autofill.SaveInfo
import android.service.autofill.SaveRequest
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import java.util.UUID

/**
 * Offers Vossken next to login fields, and to save what was typed into them. The vault counts as locked here, so the
 * offer is the same on every screen and says nothing about what is in it.
 */
@RequiresApi(Build.VERSION_CODES.R)
class LoginAutofillService : AutofillService() {
    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback,
    ) = callback.onSuccess(
        try {
            request.fillContexts.lastOrNull()?.structure?.let(LoginScreen::parse)
                ?.takeIf(::canFill)?.let(::offer)
        } catch (_: Exception) {
            null
        },
    )

    private fun canFill(screen: LoginScreen) = canServe(screen.packageName, screen.website)

    /** The sheet checks the caller for good, with its certificates. */
    private fun canServe(app: String, website: Website?): Boolean {
        if (app == packageName || !HostLoader.hasVault(this)) return false
        return website == null || website.isSecure && Callers.trusted(this).mayBe(app)
    }

    // Older versions of Android don't have the newer builder.
    @Suppress("DEPRECATION")
    private fun offer(screen: LoginScreen): FillResponse? {
        val saveInfo = saveInfo(screen)
        if (screen.ids.isEmpty() && saveInfo == null) return null
        val response = FillResponse.Builder()
        if (screen.ids.isNotEmpty()) {
            val locked = Dataset.Builder(row(this))
            for (id in screen.ids) locked.setValue(id, null)
            locked.setAuthentication(sheet(screen).intentSender)
            response.addDataset(locked.build())
        }
        saveInfo?.let(response::setSaveInfo)
        return response.build()
    }

    /** Lets the system offer to save what the user types in here. */
    private fun saveInfo(screen: LoginScreen): SaveInfo? {
        val username = screen.typedUsername
        val password = screen.typedPassword
        // Apps don't say when a sign-in is done, but its fields go away.
        val whenGone =
            if (screen.website == null) SaveInfo.FLAG_SAVE_ON_ALL_VIEWS_INVISIBLE else 0
        return when {
            password != null -> SaveInfo.Builder(
                SaveInfo.SAVE_DATA_TYPE_USERNAME or SaveInfo.SAVE_DATA_TYPE_PASSWORD,
                arrayOf(password),
            ).apply { if (username != null) setOptionalIds(arrayOf(username)) }
                .setFlags(whenGone).build()
            // The password comes on the next screen.
            username != null -> SaveInfo.Builder(
                SaveInfo.SAVE_DATA_TYPE_USERNAME,
                arrayOf(username),
            ).setFlags(SaveInfo.FLAG_DELAY_SAVE).build()
            else -> null
        }
    }

    /**
     * Immutable, because it passes through the app that asks: that app could
     * otherwise claim to be a browser on any website.
     */
    private fun sheet(screen: LoginScreen): PendingIntent = PendingIntent.getActivity(
        this,
        0,
        screen.writeTo(Intent(this, LoginFillActivity::class.java))
            .setIdentifier(UUID.randomUUID().toString()),
        PendingIntent.FLAG_IMMUTABLE,
    )

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        val sheet = try {
            LoginScreen.typed(request.fillContexts.map { it.structure })
                ?.takeIf { canServe(it.packageName, it.website) }?.let(::saveSheet)
        } catch (_: Exception) {
            null
        }
        if (sheet == null) callback.onSuccess() else callback.onSuccess(sheet.intentSender)
    }

    private fun saveSheet(login: TypedLogin): PendingIntent {
        val token = TypedLogins.put(login, SystemClock.elapsedRealtime())
        return PendingIntent.getActivity(
            this,
            0,
            Intent(this, LoginSaveActivity::class.java)
                .putExtra(LoginSaveActivity.TOKEN, token).setIdentifier(token),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_ONE_SHOT,
        )
    }

    companion object {
        internal fun row(context: Context) =
            RemoteViews(context.packageName, R.layout.vossken_autofill_row)
    }
}
