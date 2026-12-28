package com.vossken.shield

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

class ClipboardGuardTest {
    @Test
    fun recognisesOnlyOurClipByItsMarker() {
        val g = ClipboardGuard()
        val m = g.arm()
        assertEquals(ClipboardGuard.Verdict.OURS, g.check(m, readable = true))
        assertEquals(ClipboardGuard.Verdict.NOT_OURS, g.check("other app", readable = true))
        assertEquals(ClipboardGuard.Verdict.NOT_OURS, g.check(null, readable = true))
    }

    @Test
    fun unreadableClipboardIsUnknownNeverCleared() {
        val g = ClipboardGuard()
        val m = g.arm()
        assertEquals(ClipboardGuard.Verdict.UNKNOWN, g.check(m, readable = false))
        assertTrue(g.isArmed, "kept for the retry on focus")
    }

    @Test
    fun forgetDisarms() {
        val g = ClipboardGuard()
        val m = g.arm()
        g.forget()
        assertFalse(g.isArmed)
        assertEquals(ClipboardGuard.Verdict.NOT_OURS, g.check(m, readable = true))
    }

    @Test
    fun everyCopyGetsAFreshRandomMarker() {
        val g = ClipboardGuard()
        val first = g.arm()
        val second = g.arm()
        assertNotEquals(first, second)
        assertEquals(32, second.length)
        assertEquals(ClipboardGuard.Verdict.NOT_OURS, g.check(first, readable = true))
        assertEquals(ClipboardGuard.Verdict.OURS, g.check(second, readable = true))
    }
}
