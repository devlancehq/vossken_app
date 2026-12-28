package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class ItemTextsTest {
    @Test
    fun `letters are the ones of the app`() {
        assertEquals("GI", ItemTexts.letters("GitHub"))
        assertEquals("MB", ItemTexts.letters("  my bank account"))
        assertEquals("ÉC", ItemTexts.letters("école"))
        assertEquals("X", ItemTexts.letters("x"))
        assertEquals("2F", ItemTexts.letters("(2fa)"))
        assertNull(ItemTexts.letters("– 🙂"))
        assertNull(ItemTexts.letters(""))
    }

    @Test
    fun `search needs every word somewhere`() {
        fun item(name: String, username: String, vararg folders: String) =
            Results.Item(name, "1", name, username, folders.toList(), false)
        val items = listOf(item("GitHub", "alice", "Work"), item("GitLab", "bob"), item("Bank", ""))
        fun names(query: String) = ItemTexts.search(items, query).map { it.name }
        assertEquals(listOf("GitHub", "GitLab"), names("GIT"))
        assertEquals(listOf("GitHub"), names(" git work "))
        assertEquals(listOf("GitLab"), names("bob"))
        assertEquals(3, names("").size)
    }

    @Test
    fun `lines leave out empty parts`() {
        assertEquals("alice · Work › Code", ItemTexts.line("", "alice", ItemTexts.path(listOf("Work", "Code"))))
    }
}
