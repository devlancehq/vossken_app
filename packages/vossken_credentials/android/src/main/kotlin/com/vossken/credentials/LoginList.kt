package com.vossken.credentials

import androidx.annotation.StringRes

/** Which items can fill in a screen, and why others can't. */
internal object LoginList {
    /** A text that takes [website] if there is one. */
    data class Reason(@StringRes val text: Int, val website: String? = null)

    /** Null if [item] can be chosen. [codeOnly]: the screen only asks for a 2FA code. */
    fun reason(item: Results.Item, codeOnly: Boolean): Reason? = when (item.reason) {
        "" -> if (codeOnly && !item.hasCode) Reason(R.string.vossken_reason_no_code) else null
        "noWebsite" -> Reason(R.string.vossken_reason_no_website)
        "otherApp" -> Reason(R.string.vossken_reason_other_app)
        else ->
            if (item.website.isEmpty()) Reason(R.string.vossken_reason_other_website)
            else Reason(R.string.vossken_reason_website, item.website)
    }
}
