package com.vossken.scan

import java.lang.ref.WeakReference

/** How a scan ended. */
sealed interface ScanOutcome {
    data class Text(val text: String) : ScanOutcome
    data object Closed : ScanOutcome
    data class Failed(val code: String) : ScanOutcome
}

/**
 * The one open scan, in process: the decoded text goes from [ScanActivity] to the plugin through
 * here, never through an Intent (no extras, no result data). Main thread only.
 */
internal object ScanBridge {
    private var onDone: ((ScanOutcome) -> Unit)? = null
    private var activity: WeakReference<ScanActivity>? = null

    val isOpen: Boolean get() = onDone != null

    fun begin(done: (ScanOutcome) -> Unit) {
        onDone = done
    }

    fun attach(a: ScanActivity) {
        activity = WeakReference(a)
    }

    /** Hands back the first outcome only; later ones are dropped. */
    fun finish(outcome: ScanOutcome) {
        val done = onDone ?: return
        onDone = null
        done(outcome)
    }

    /** Closes the scanner (vault lock, engine gone): the scan answers [ScanOutcome.Closed]. */
    fun close() {
        activity?.get()?.finish()
        activity = null
        finish(ScanOutcome.Closed)
    }

    fun detach(a: ScanActivity) {
        if (activity?.get() === a) activity = null
        // An activity that goes away without a result (back, screen off, system) = closed.
        finish(ScanOutcome.Closed)
    }
}
