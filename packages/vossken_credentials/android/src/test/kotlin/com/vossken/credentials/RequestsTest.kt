package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFalse

class RequestsTest {
    private val files = DeviceFiles("/data/links.json", "/data/used.json", "/data/bio.json", "/data/links-saved.json")
    private val caller = Caller.Web("https://github.com")
    private val options = """{"challenge":"abc","rp":{"id":"github.com"}}"""

    private fun read(bytes: ByteArray) = JsonObject.of(Json.parse(bytes))

    @Test
    fun `a new passkey goes into a new or an existing item`() {
        val all = read(
            Requests.passkeyCreate(files, caller, options, Target.NewItem("github.com"), false),
        )
        assertEquals("/data/links.json", all.string("assetLinksCache"))
        assertEquals("/data/used.json", all.string("lastUsed"))
        val new = all.obj("request")
        assertEquals(options, new.string("options"))
        assertEquals("github.com", new.string("newItemName"))
        assertFalse("itemId" in new.map)
        assertFalse("replace" in new.map)

        val existing = read(
            Requests.passkeyCreate(files, caller, options, Target.Item("item", "3"), true),
        ).obj("request")
        assertEquals("item", existing.string("itemId"))
        assertEquals("3", existing.string("rev"))
        assertEquals(true, existing.bool("replace"))
        assertFalse("newItemName" in existing.map)
    }

    @Test
    fun `a login is saved as a new item or updates one`() {
        val find = read(Requests.saveMatches(files, caller, "me", "p"))
        assertEquals("/data/links-saved.json", find.string("savedLinks"))
        assertFalse("itemId" in find.obj("request").map || "newItemName" in find.obj("request").map)

        val new = read(Requests.save(files, caller, "me", "p", Target.NewItem("GitHub"))).obj("request")
        assertEquals(
            listOf("me", "p", "GitHub"),
            listOf(new.string("username"), new.string("password"), new.string("newItemName")),
        )
        val update = read(Requests.save(files, caller, "me", "p", Target.Item("a", "2"))).obj("request")
        assertEquals("a" to "2", update.string("itemId") to update.string("rev"))
    }

    @Test
    fun `signing names the passkey and the hash`() {
        val passkey = Results.Passkey("item", "field", "GitHub", "alice", "", emptyList())
        val request = read(
            Requests.passkeyGet(files, caller, options, passkey, byteArrayOf(-1, -2)),
        ).obj("request")
        assertEquals("item", request.string("itemId"))
        assertEquals("field", request.string("fieldId"))
        assertEquals("__4", request.string("clientDataHash"))
    }

    @Test
    fun `the user agent has only characters that the core accepts`() {
        assertEquals("Vossken/0.1.0", Requests.userAgent("0.1.0 (debug)"))
        assertEquals("Vossken/0", Requests.userAgent(null))
        assertEquals("Vossken/0", Requests.userAgent("ü"))
    }

    @Test
    fun `encodes a password as UTF-8`() {
        assertContentEquals("pässwörd 😀".toByteArray(), Requests.utf8(StringBuilder("pässwörd 😀")))
    }
}
