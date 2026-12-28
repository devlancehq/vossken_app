package com.vossken.credentials

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class LoginFieldsTest {
    private val password = FieldInfo(htmlType = "password")
    private val text = FieldInfo(htmlType = "text")
    private val github = Website("github.com", "https")
    private val other = Website("ads.example", "https")

    private fun find(vararg fields: FieldInfo) = LoginFields.find(fields.toList())

    @Test
    fun `explicit marks win`() {
        assertEquals(
            LoginFields(1, 2, 3),
            find(
                text,
                FieldInfo(autocomplete = "username webauthn"),
                FieldInfo(hints = listOf("password")),
                FieldInfo(autocomplete = "one-time-code"),
            ),
        )
    }

    @Test
    fun `an unmarked username is the text field before the password`() {
        assertEquals(LoginFields(1, 2, null), find(text, text, password, text))
        assertEquals(LoginFields(null, 0, null), find(password, text))
    }

    @Test
    fun `reads the input types of apps`() {
        assertEquals(LoginFields(0, 1, null), find(FieldInfo(inputType = 0x21), FieldInfo(inputType = 0x81)))
        assertEquals(LoginFields(null, 0, null), find(FieldInfo(inputType = 0x12)))
    }

    @Test
    fun `an unnamed field is not a code and a code is never a password`() {
        assertTrue(find(text, FieldInfo(htmlType = "tel")).isEmpty)
        assertEquals(
            LoginFields(null, null, 0),
            find(FieldInfo(htmlType = "password", autocomplete = "one-time-code")),
        )
    }

    private fun named(vararg names: String) = text.copy(names = names.toList())

    @Test
    fun `finds a code by a clear name or label`() {
        for (name in listOf(
            "totpmfa", "otp", "otpCode", "mfa_code", "user[otp]", "2FACode", "Enter your MFA Code:",
            "Two-factor code", "One-time password", "Code from your authenticator app",
        )) {
            assertEquals(0, find(named(name)).code, name)
        }
        assertEquals(LoginFields(0, 1, 2), find(text, password, named("totpmfa", "Enter your MFA Code:")))
        assertEquals(0, find(FieldInfo(inputType = 2, names = listOf("otp_input"))).code)
        assertEquals(0, find(named("otp").copy(autocomplete = "off", maxLength = 6)).code)
    }

    @Test
    fun `other fields are not taken for a code`() {
        for (name in listOf(
            "postal-code", "promoCode", "Security code", "footprint", "farmfamily", "Verification code",
            "mfa-recovery-code", "Phone number for 2FA", "code",
        )) {
            assertEquals(null, find(named(name)).code, name)
        }
        assertEquals(LoginFields(null, 0, null), find(password.copy(names = listOf("Password or OTP"))))
        assertEquals(null, find(named("otp").copy(autocomplete = "postal-code")).code)
        assertEquals(null, find(named("otp-1").copy(maxLength = 1)).code)
        assertEquals(null, find(named("otp").copy(htmlType = "email")).code)
    }

    @Test
    fun `a new password is not filled in`() {
        val new = FieldInfo(htmlType = "password", autocomplete = "new-password")
        assertTrue(find(new).isEmpty)
        assertEquals(1, find(new, password, new).password)
    }

    @Test
    fun `saves the new password with the username before it`() {
        val new = FieldInfo(htmlType = "password", autocomplete = "new-password")
        fun typed(vararg fields: FieldInfo) = LoginFields.findTyped(fields.toList())
        assertEquals(LoginFields(0, 1, null), typed(text, new, new))
        assertEquals(LoginFields(0, 2, null), typed(text, password, new))
        assertEquals(LoginFields(0, 1, null), typed(text, password))
        assertEquals(LoginFields(0, null, null), typed(FieldInfo(autocomplete = "username")))
        assertTrue(typed(text).isEmpty)
    }

    @Test
    fun `fields of another website in the page don't count`() {
        val fields = listOf(
            FieldInfo(autocomplete = "username", website = other),
            password.copy(website = other),
            FieldInfo(autocomplete = "username", website = github, focused = true),
            password.copy(website = github),
        )
        assertEquals(LoginFields(2, 3, null), LoginFields.find(fields))
        assertEquals(github, LoginFields.websiteOf(fields))
        val insecure = fields.map { it.copy(website = it.website?.copy(scheme = "http")) }
        assertEquals("http", LoginFields.websiteOf(insecure)?.scheme)
    }
}
