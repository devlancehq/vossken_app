package com.vossken.credentials

import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CallerTest {
    private val cert = byteArrayOf(1, 2, 3)

    @Test
    fun `is sent as the core expects it`() {
        assertEquals(
            """{"kind":"web","origin":"https://github.com"}""",
            Json.encode(Caller.web("https://github.com/")!!.toJson()),
        )
        val app = Caller.app("com.example.app", listOf(cert, cert))!!
        assertEquals(listOf("kind", "package", "certs", "certs512"), app.toJson().keys.toList())
        assertEquals(listOf(64), app.certs.map { it.length })
        assertEquals(listOf(128), app.certs512.map { it.length })
    }

    @Test
    fun `refuses unclear websites and apps`() {
        val origins = listOf(
            null, "", "github.com", "http://github.com", "https://", "https://a.com/path",
            "https://u@a.com", "https://a.com:x", "https://a.com:", "https://a.com?x", "https://a b.com",
        )
        for (origin in origins) assertNull(Caller.web(origin), origin)
        assertNull(Caller.app("com.example", emptyList()))
        assertNull(Caller.app("not a package", listOf(cert)))
    }

    @Test
    fun `reads the host of an origin`() {
        assertEquals("github.com", Caller.web("https://GitHub.com:8443")!!.host)
    }

    @Test
    fun `the origin of an app is its certificate`() {
        val origin = Origins.apkKeyHash(cert)
        assertTrue(Regex("android:apk-key-hash:[A-Za-z0-9_-]{43}").matches(origin), origin)
    }

    @Test
    fun `every browser on the list has release certificates`() {
        val list = JsonObject.of(
            Json.parse(File("src/main/res/raw/vossken_browsers.json").readText()),
        ).list("apps").map { JsonObject.of(it).obj("info") }
        assertTrue(list.isNotEmpty())
        for (browser in list) {
            val signatures = browser.list("signatures").map(JsonObject::of)
            assertTrue(signatures.isNotEmpty(), browser.string("package_name"))
            for (signature in signatures) {
                assertEquals("release", signature.string("build"))
                val fingerprint = signature.string("cert_fingerprint_sha256")
                assertTrue(Regex("([0-9A-F]{2}:){31}[0-9A-F]{2}").matches(fingerprint), fingerprint)
            }
        }
    }
}
