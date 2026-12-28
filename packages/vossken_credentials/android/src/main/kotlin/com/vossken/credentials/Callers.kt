package com.vossken.credentials

import android.content.Context
import android.content.pm.PackageManager
import android.content.pm.SigningInfo
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.credentials.provider.CallingAppInfo

internal object Callers {
    @Volatile
    private var browsers: String? = null

    private fun browsers(context: Context): String = browsers
        ?: context.resources.openRawResource(R.raw.vossken_browsers).bufferedReader()
            .use { it.readText() }
            .also { browsers = it }

    fun trusted(context: Context): Browsers = Browsers.parse(browsers(context))

    /**
     * Null refuses the caller. An app that names a website has to be on the list
     * of browsers. It is never treated as a plain app instead.
     */
    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    fun of(context: Context, info: CallingAppInfo): Caller? {
        if (info.packageName == context.packageName) return null
        return try {
            if (info.isOriginPopulated()) {
                Caller.web(info.getOrigin(browsers(context)))
            } else {
                Caller.app(info.packageName, certs(info.signingInfo))
            }
        } catch (_: Exception) {
            null
        }
    }

    /** The website or app that a [screen] with login fields belongs to. Null refuses it. */
    @RequiresApi(Build.VERSION_CODES.R)
    fun of(context: Context, screen: LoginScreen): Caller? {
        val certs = certsOf(context, screen.packageName) ?: return null
        val app = Caller.app(screen.packageName, certs) ?: return null
        return trusted(context).caller(app, screen.website)
    }

    /**
     * The website or app that a [login] was typed into. Android may hide an app,
     * which is then known by name only until a login is filled in there.
     */
    @RequiresApi(Build.VERSION_CODES.R)
    fun of(context: Context, login: TypedLogin): Caller? {
        val certs = certsOf(context, login.packageName)
        if (login.packageName == context.packageName) return null
        if (certs == null) {
            return if (login.website == null) Caller.unconfirmedApp(login.packageName) else null
        }
        val app = Caller.app(login.packageName, certs) ?: return null
        return trusted(context).caller(app, login.website)
    }

    /** Null if Android doesn't show the app, and for this app itself. */
    @RequiresApi(Build.VERSION_CODES.P)
    private fun certsOf(context: Context, packageName: String): List<ByteArray>? {
        if (packageName == context.packageName) return null
        return try {
            context.packageManager
                .getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.let(::certs)
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    /** All signers, or the only signer's certificates from the oldest to the current one. */
    @RequiresApi(Build.VERSION_CODES.P)
    private fun certs(info: SigningInfo): List<ByteArray> {
        val signatures =
            if (info.hasMultipleSigners()) info.apkContentsSigners else info.signingCertificateHistory
        return signatures?.map { it.toByteArray() } ?: emptyList()
    }

    @RequiresApi(Build.VERSION_CODES.P)
    fun currentCert(info: SigningInfo): ByteArray? {
        val certs = certs(info)
        return if (info.hasMultipleSigners()) certs.firstOrNull() else certs.lastOrNull()
    }
}
