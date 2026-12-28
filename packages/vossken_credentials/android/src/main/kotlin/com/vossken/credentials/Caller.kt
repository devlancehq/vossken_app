package com.vossken.credentials

import java.security.MessageDigest
import java.util.Base64

/** Who asks for a passkey or a login, from what Android says and never from the caller's own claims. */
internal sealed interface Caller {
    fun toJson(): Map<String, Any?>

    /** A trusted browser, for the website with this https [origin]. */
    data class Web(val origin: String) : Caller {
        override fun toJson() = mapOf("kind" to "web", "origin" to origin)

        val host: String? get() = Origins.httpsHost(origin)
    }

    /** An app, with the SHA-256 and SHA-512 of its signing certificates. */
    data class App(
        val packageName: String,
        val certs: List<String>,
        val certs512: List<String>,
    ) : Caller {
        override fun toJson() = mapOf(
            "kind" to "app",
            "package" to packageName,
            "certs" to certs,
            "certs512" to certs512,
        )
    }

    companion object {
        /** The most that the core accepts. */
        private const val MAX_CERTS = 64

        private val PACKAGE = Regex("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+$")

        /** Null if the name looks wrong or no certificate is known. */
        fun app(packageName: String, certs: List<ByteArray>): App? {
            if (packageName.length > 255 || !PACKAGE.matches(packageName)) return null
            if (certs.isEmpty() || certs.size > MAX_CERTS) return null
            return App(
                packageName,
                certs.map { Certs.hex("SHA-256", it) }.distinct(),
                certs.map { Certs.hex("SHA-512", it) }.distinct(),
            )
        }

        /** An app whose certificates Android doesn't show. It can save a login, but gets none. */
        fun unconfirmedApp(packageName: String): App? =
            if (packageName.length > 255 || !PACKAGE.matches(packageName)) null
            else App(packageName, emptyList(), emptyList())

        /** Null for anything but an https origin. */
        fun web(origin: String?): Web? {
            if (origin == null || Origins.httpsHost(origin) == null) return null
            return Web(origin.trimEnd('/'))
        }
    }
}

/** The browsers that may speak for a website, by package name and signing certificate. */
internal class Browsers private constructor(private val certs: Map<String, Set<String>>) {
    fun mayBe(packageName: String): Boolean = packageName in certs

    /**
     * Who asks on a page of [app] with [website]. An app that shows a website
     * and isn't a trusted browser is refused. As a plain app it could show any
     * website and receive its login.
     */
    fun caller(app: Caller.App, website: Website?): Caller? {
        if (website == null) return app
        if (certs[app.packageName].orEmpty().intersect(app.certs.toSet()).isEmpty()) return null
        return if (website.isSecure) Caller.web("https://${website.host}") else null
    }

    companion object {
        /** Nobody is trusted if the list can't be read. */
        fun parse(json: String): Browsers = try {
            Browsers(
                JsonObject.of(Json.parse(json)).list("apps").associate {
                    val info = JsonObject.of(it).obj("info")
                    info.string("package_name") to info.list("signatures").map { signature ->
                        JsonObject.of(signature).string("cert_fingerprint_sha256")
                            .replace(":", "").lowercase()
                    }.toSet()
                },
            )
        } catch (_: JsonException) {
            Browsers(emptyMap())
        }
    }
}

/** The website that a screen says it shows. */
internal data class Website(val host: String, val scheme: String?) {
    val isSecure: Boolean get() = scheme.equals("https", ignoreCase = true)
}

internal object Certs {
    fun digest(algorithm: String, der: ByteArray): ByteArray =
        MessageDigest.getInstance(algorithm).digest(der)

    fun hex(algorithm: String, der: ByteArray): String =
        digest(algorithm, der).joinToString("") { "%02x".format(it.toInt() and 0xff) }
}

internal object Origins {
    /** The lowercase host of `https://host[:port]`, or null. */
    fun httpsHost(origin: String): String? {
        val text = origin.trimEnd('/')
        if (!text.startsWith("https://", ignoreCase = true)) return null
        val rest = text.substring("https://".length)
        if (rest.any { it in "/@?#" || it.isWhitespace() }) return null
        val host = rest.substringBefore(':')
        val port = rest.substringAfter(':', "")
        val badPort = ':' in rest && (port.isEmpty() || !port.all { it in '0'..'9' })
        return if (host.isEmpty() || badPort) null else host.lowercase()
    }

    /** The WebAuthn origin of an Android app. */
    fun apkKeyHash(cert: ByteArray): String =
        "android:apk-key-hash:" +
            Base64.getUrlEncoder().withoutPadding().encodeToString(Certs.digest("SHA-256", cert))
}
