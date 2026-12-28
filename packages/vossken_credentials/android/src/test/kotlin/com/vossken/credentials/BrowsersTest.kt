package com.vossken.credentials

import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BrowsersTest {
    private val list = File("src/main/res/raw/vossken_browsers.json").readText()
    private val browsers = Browsers.parse(list)
    private val chrome = Caller.App(
        "com.android.chrome",
        listOf("f0fd6c5b410f25cb25c3b53346c8972fae30f8ee7411df910480ad6b2d60db83"),
        emptyList(),
    )
    private val github = Website("github.com", "https")

    @Test
    fun `a trusted browser speaks for its website`() {
        assertEquals(Caller.web("https://github.com"), browsers.caller(chrome, github))
        assertEquals(chrome, browsers.caller(chrome, null))
    }

    @Test
    fun `Android shows every listed browser to the app`() {
        fun names(text: String, pattern: String) =
            Regex(pattern).findAll(text).map { it.groupValues[1] }.toSortedSet()
        assertEquals<Set<String>>(
            names(list, "\"package_name\": \"([^\"]+)\""),
            names(File("src/main/AndroidManifest.xml").readText(), "<package android:name=\"([^\"]+)\"") -
                "com.google.android.gms",
        )
    }

    @Test
    fun `only a secure page counts`() {
        for (scheme in listOf("http", null, "")) {
            assertNull(browsers.caller(chrome, github.copy(scheme = scheme)), scheme)
        }
        assertNull(browsers.caller(chrome, Website("github.com/@evil.com", "https")))
    }

    @Test
    fun `an app with a website is refused, also with a browser's name`() {
        val fake = chrome.copy(certs = listOf("00".repeat(32)))
        val app = chrome.copy(packageName = "com.example.app")
        assertNull(browsers.caller(fake, github))
        assertNull(browsers.caller(app, github))
        assertEquals(app, browsers.caller(app, null))
        assertFalse(browsers.mayBe("com.example.app"))
        assertTrue(browsers.mayBe("com.android.chrome"))
    }

    @Test
    fun `a broken list trusts nobody`() {
        for (broken in listOf("", "{}", """{"apps":[{}]}""")) {
            assertNull(Browsers.parse(broken).caller(chrome, github), broken)
        }
    }
}
