package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertSame

class TypedLoginTest {
    private val site = Website("github.com", "https")

    private fun step(username: String, password: String, website: Website? = site, app: String = "browser") =
        TypedLogin(app, website, username, password)

    @Test
    fun `joins the steps of a sign-in`() {
        val login = TypedLogin.of(listOf(step("old", ""), step("me", ""), step("", "p")))!!
        assertEquals(listOf("me", "p"), listOf(login.username, login.password))
        assertEquals(site, login.website)
        // What comes after the password belongs to something else.
        assertEquals("", TypedLogin.of(listOf(step("", "p"), step("me", "")))!!.username)
    }

    @Test
    fun `never joins other apps or websites`() {
        val other = Website("evil.com", "https")
        assertEquals("", TypedLogin.of(listOf(step("me", "", other), step("", "p")))!!.username)
        assertEquals("", TypedLogin.of(listOf(step("me", "", app = "x"), step("", "p")))!!.username)
    }

    @Test
    fun `needs a password`() {
        assertNull(TypedLogin.of(listOf(step("me", ""))))
        assertNull(TypedLogin.of(emptyList()))
    }

    @Test
    fun `is handed over once and not for long`() {
        val login = step("me", "p")
        val token = TypedLogins.put(login, now = 1000)
        assertNull(TypedLogins.take("other", 1000))
        assertSame(login, TypedLogins.take(token, 2000))
        assertNull(TypedLogins.take(token, 2000))
        assertNull(TypedLogins.take(TypedLogins.put(login, 1000), 1000 + 5 * 60 * 1000 + 1))
    }
}
