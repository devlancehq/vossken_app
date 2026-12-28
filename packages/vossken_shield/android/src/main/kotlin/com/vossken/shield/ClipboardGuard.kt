package com.vossken.shield

import java.security.SecureRandom

/**
 * Tells whether the clipboard still holds our clip without reading its text:
 * each copy is labelled with a random marker, and only the label is compared.
 */
class ClipboardGuard(private val random: SecureRandom = SecureRandom()) {
    enum class Verdict { OURS, NOT_OURS, UNKNOWN }

    private var marker: String? = null

    val isArmed: Boolean get() = marker != null

    /** A new marker for the clip about to be set. */
    fun arm(): String {
        forget()
        val bytes = ByteArray(16).also(random::nextBytes)
        val m = bytes.joinToString("") { "%02x".format(it) }
        marker = m
        return m
    }

    /**
     * [readable] = Android lets us look at the clipboard right now (window focus on Android 10+);
     * [currentLabel] = the current clip's label (`null` when the clipboard is empty).
     */
    fun check(currentLabel: CharSequence?, readable: Boolean): Verdict {
        val m = marker ?: return Verdict.NOT_OURS
        if (!readable) return Verdict.UNKNOWN
        return if (currentLabel?.toString() == m) Verdict.OURS else Verdict.NOT_OURS
    }

    fun forget() {
        marker = null
    }
}
