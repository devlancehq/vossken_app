package com.vossken.credentials

import java.util.Base64
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class WebAuthnJsonTest {
    @Test
    fun `reads rpIds and user name`() {
        assertEquals("github.com", WebAuthnJson.createRpId("""{"rp":{"id":"github.com","name":"GitHub"},"user":{"name":"me"}}"""))
        assertNull(WebAuthnJson.createRpId("""{"rp":{"name":"x"}}"""))
        assertNull(WebAuthnJson.createRpId("junk"))
        assertEquals("a.com", WebAuthnJson.getRpId("""{"rpId":"a.com","challenge":"x"}"""))
        assertEquals("me", WebAuthnJson.createUserName("""{"user":{"name":"me","displayName":"Me"}}"""))
    }

    @Test
    fun `client data for apps, and refused without a clean challenge`() {
        val cd = WebAuthnJson.clientData("webauthn.get", """{"challenge":"abc-_1"}""", "android:apk-key-hash:xyz", "com.example")!!
        assertEquals(
            """{"type":"webauthn.get","challenge":"abc-_1","origin":"android:apk-key-hash:xyz","crossOrigin":false,"androidPackageName":"com.example"}""",
            String(cd),
        )
        assertNull(WebAuthnJson.clientData("webauthn.get", """{"challenge":"a\"b"}""", "o", null))
        assertNull(WebAuthnJson.clientData("webauthn.get", """{}""", "o", null))
    }

    @Test
    fun `puts client data into the response`() {
        val out = WebAuthnJson.withClientData("""{"id":"x","response":{"clientDataJSON":"e30","signature":"s"}}""", "{}".toByteArray() + 1)!!
        val r = JsonObject.of(Json.parse(out)).obj("response")
        assertEquals(Base64.getUrlEncoder().withoutPadding().encodeToString("{}".toByteArray() + 1), r.string("clientDataJSON"))
        assertEquals("s", r.string("signature"))
        assertNull(WebAuthnJson.withClientData("""{"response":{}}""", byteArrayOf(1)))
    }
}
