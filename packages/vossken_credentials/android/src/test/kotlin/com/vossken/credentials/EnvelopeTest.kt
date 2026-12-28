package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class EnvelopeTest {
    private fun code(json: String?) =
        assertFailsWith<CoreFailure> { Envelope.data(json?.toByteArray()) }.code

    @Test
    fun `ok returns data and zeroes the bytes`() {
        val b = """{"ok":true,"data":{"handle":7}}""".toByteArray()
        assertEquals(7L, Results.handle(Envelope.data(b)))
        assertTrue(b.all { it == 0.toByte() })
    }

    @Test
    fun `error codes map, unknown and malformed fail closed as INTERNAL`() {
        assertEquals(CoreCode.WRONG_PASSWORD, code("""{"ok":false,"error":{"code":"WRONG_PASSWORD","message":"x"}}"""))
        assertEquals(CoreCode.CONFLICT, code("""{"ok":false,"error":{"code":"CONFLICT","message":"x"}}"""))
        assertEquals(CoreCode.INTERNAL, code("""{"ok":false,"error":{"code":"SOMETHING_NEW"}}"""))
        assertEquals(CoreCode.INTERNAL, code("""{"ok":false}"""))
        assertEquals(CoreCode.INTERNAL, code("""{"ok":"yes","data":1}"""))
        assertEquals(CoreCode.INTERNAL, code("not json"))
        assertEquals(CoreCode.INTERNAL, code(null))
    }

    @Test
    fun `failure message carries only the code`() {
        val e = assertFailsWith<CoreFailure> {
            Envelope.data("""{"ok":false,"error":{"code":"IO_ERROR","message":"/data/user/0/secret path"}}""".toByteArray())
        }
        assertEquals("IO_ERROR", e.message)
    }
}
