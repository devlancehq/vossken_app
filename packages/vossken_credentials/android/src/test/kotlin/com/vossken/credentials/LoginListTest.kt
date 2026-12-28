package com.vossken.credentials

import com.vossken.credentials.LoginList.Reason
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class LoginListTest {
    private val item = Results.Item("a", "1", "GitHub", "me", emptyList(), true, "github.com")

    @Test
    fun `an item without a reason can be chosen`() {
        assertNull(LoginList.reason(item, codeOnly = false))
        assertNull(LoginList.reason(item.copy(hasCode = true), codeOnly = true))
    }

    @Test
    fun `says why an item can't be chosen`() {
        fun reason(reason: String, website: String = "") =
            LoginList.reason(item.copy(reason = reason, website = website), codeOnly = false)
        assertEquals(Reason(R.string.vossken_reason_no_code), LoginList.reason(item, codeOnly = true))
        assertEquals(Reason(R.string.vossken_reason_no_website), reason("noWebsite"))
        assertEquals(Reason(R.string.vossken_reason_other_app), reason("otherApp"))
        assertEquals(Reason(R.string.vossken_reason_website, "gitlab.com"), reason("otherSite", "gitlab.com"))
        assertEquals(Reason(R.string.vossken_reason_other_website), reason("otherSite"))
        assertEquals(Reason(R.string.vossken_reason_other_website), reason("something new"))
    }
}
