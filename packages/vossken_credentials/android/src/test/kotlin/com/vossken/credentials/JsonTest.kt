package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class JsonTest {
    @Test
    fun `parses objects, arrays, numbers, escapes`() {
        val v = Json.parse("""{"a":[1,-2.5,true,null],"b":"x\"\\\u00e9\ud83d\ude00"}""") as Map<*, *>
        assertEquals(listOf(1L, -2.5, true, null), v["a"])
        assertEquals("x\"\\é\uD83D\uDE00", v["b"])
    }

    @Test
    fun `round trips through encode`() {
        val m = linkedMapOf("k" to "line\nbreak\u0001", "n" to 3L, "l" to listOf("a", false))
        assertEquals(m, Json.parse(Json.encode(m)))
    }

    @Test
    fun `strict - rejects junk`() {
        for (bad in listOf(
            "", "{", "{\"a\":1,}", "[1,]", "{\"a\":1}x", "{\"a\":1,\"a\":2}", "01", "1.", "\"\\x\"",
            "\"\\ud800\"", "\"a\u0001\"", "tru", "{a:1}", "[".repeat(100) + "]".repeat(100),
        )) {
            assertFailsWith<JsonException>(bad) { Json.parse(bad) }
        }
    }
}
