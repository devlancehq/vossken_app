package com.vossken.credentials

import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.Window
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import androidx.annotation.RequiresApi
import androidx.annotation.StringRes
import androidx.appcompat.app.AppCompatActivity
import androidx.core.widget.NestedScrollView
import com.google.android.material.bottomsheet.BottomSheetBehavior
import com.google.android.material.bottomsheet.BottomSheetDialog
import com.google.android.material.bottomsheet.BottomSheetDragHandleView
import com.google.android.material.button.MaterialButton

/**
 * A sheet over the browser or app that asked. It unlocks the vault for this one
 * request. Leaving the sheet cancels the request, and its end locks the vault.
 */
@RequiresApi(Build.VERSION_CODES.R)
internal abstract class SheetActivity : AppCompatActivity() {
    protected lateinit var views: SheetViews
        private set

    private val worker = Worker()
    private var host: CredentialsHost? = null
    private var session: VaultSession? = null
    private var dialog: BottomSheetDialog? = null
    private lateinit var content: FrameLayout
    private lateinit var actions: FrameLayout
    private var answered = false
    private var askingBiometrics = false

    /** Handles the request. */
    protected abstract fun start()

    /** Tells the system that the user cancelled. */
    protected abstract fun answerCancelled()

    /** Tells the system that it failed. */
    protected abstract fun answerFailed()

    final override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        protect(window)
        // The request's state is gone after the system ended the process.
        if (savedInstanceState != null) return finishCancelled()
        host = HostLoader.load(this)
        views = SheetViews(this, host)
        dialog = createDialog()
        session = try {
            host?.let { VaultSession(applicationContext, it) }
        } catch (_: Exception) {
            null
        }
        if (session == null) fail() else start()
    }

    /** No screenshots, and no other app fills in the fields. */
    private fun protect(window: Window) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) window.setHideOverlayWindows(true)
        window.decorView.importantForAutofill =
            View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
    }

    private fun createDialog(): BottomSheetDialog {
        val side = views.dp(24)
        content = FrameLayout(this).apply { setPadding(side, 0, side, views.dp(8)) }
        // Stays below the scrolling part, so that the main action is always visible.
        actions = FrameLayout(this).apply { setPadding(side, views.dp(8), side, views.dp(16)) }
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            addView(BottomSheetDragHandleView(this@SheetActivity))
            addView(
                NestedScrollView(this@SheetActivity).apply {
                    defaultFocusHighlightEnabled = false
                    addView(content)
                },
                LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT, 1f),
            )
            addView(actions, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
        }
        return BottomSheetDialog(this).apply {
            setContentView(root)
            window?.let(::protect)
            @Suppress("DEPRECATION")
            window?.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE)
            behavior.skipCollapsed = true
            behavior.state = BottomSheetBehavior.STATE_EXPANDED
            setOnCancelListener { finishCancelled() }
            show()
        }
    }

    final override fun onStop() {
        super.onStop()
        if (!isChangingConfigurations && !askingBiometrics) finishCancelled()
    }

    final override fun onDestroy() {
        endSession()
        dialog?.setOnCancelListener(null)
        dialog?.dismiss()
        super.onDestroy()
    }

    private fun endSession() {
        val session = session
        this.session = null
        worker.close { session?.end() }
    }

    // Answers. Only the first one counts.

    protected fun finishWith(answer: () -> Unit) {
        if (answered) return
        answered = true
        answer()
        endSession()
        finish()
    }

    protected fun finishCancelled() = finishWith(::answerCancelled)

    protected fun finishFailed() = finishWith(::answerFailed)

    // Steps

    /** Runs [task] in the background, then [done] if the sheet is still open. */
    protected fun <T> step(
        task: (VaultSession) -> T,
        onError: (Throwable) -> Unit = ::fail,
        done: (T) -> Unit,
    ) {
        val session = session ?: return
        worker.run({ task(session) }) { result ->
            if (!answered) result.fold(done, onError)
        }
    }

    protected fun show(content: View, actions: View?) {
        this.content.removeAllViews()
        this.content.addView(content)
        this.actions.removeAllViews()
        this.actions.visibility = if (actions == null) View.GONE else View.VISIBLE
        actions?.let(this.actions::addView)
    }

    protected fun showProgress(@StringRes title: Int, line: String?) = show(
        views.column(
            views.header(getString(title), line),
            views.progress().apply { layoutParams = views.wide(24) },
            // Room below, because there are no buttons.
            View(this).apply { minimumHeight = views.dp(24) },
        ),
        null,
    )

    /** Says why it can't go on. Closing it is a failure for the caller. */
    protected fun showFailure(title: String, text: String) = show(
        views.header(title, text),
        views.trailing(views.filled(getString(R.string.vossken_close), onClick = ::finishFailed)),
    )

    protected fun fail(error: Throwable? = null) = when {
        error is NoSecretKey -> showFailure(
            getString(R.string.vossken_no_secret_key_title),
            getString(R.string.vossken_no_secret_key_text),
        )
        error is CoreFailure && error.code == CoreCode.CONFLICT -> showFailure(
            getString(R.string.vossken_changed_title),
            getString(R.string.vossken_changed_text),
        )
        else -> showFailure(
            getString(R.string.vossken_failed_title),
            getString(R.string.vossken_failed_text),
        )
    }

    /** Checks that the website knows an app that asks for its passkeys. */
    protected fun checkCaller(
        caller: Caller,
        website: String,
        @StringRes title: Int,
        onRefused: () -> Unit,
        next: () -> Unit,
    ) {
        if (caller !is Caller.App) return next()
        showProgress(title, getString(R.string.vossken_checking_app))
        step({ it.isAppOf(website, caller) }) { verified ->
            if (verified) next() else onRefused()
        }
    }

    protected fun showAppRefused(caller: Caller, website: String) {
        val app = (caller as? Caller.App)?.packageName.orEmpty()
        showFailure(
            getString(R.string.vossken_app_refused_title),
            getString(R.string.vossken_app_refused_text, website, appName(app)),
        )
    }

    /** What [packageName] calls itself, or its package name. */
    protected fun appName(packageName: String): String = try {
        packageManager.getApplicationLabel(packageManager.getApplicationInfo(packageName, 0))
            .toString().ifBlank { packageName }
    } catch (_: PackageManager.NameNotFoundException) {
        packageName
    }

    // Unlocking, which also confirms that it is the user

    protected fun unlock(reason: String, next: () -> Unit) {
        showProgress(R.string.vossken_unlock_title, reason)
        val available = VaultSession.biometricsAvailable(this)
        step({ it.open() to it.biometricGate(available) }) { (status, gate) ->
            UnlockForm(reason, status.binding, gate, next).show()
        }
    }

    private inner class UnlockForm(
        private val reason: String,
        private val binding: String,
        private val gate: Results.BiometricGate,
        private val next: () -> Unit,
    ) {
        private val biometrics = Biometrics.of(this@SheetActivity)
        private val notice = views.body("", top = 16).apply { visibility = View.GONE }
        private val field =
            views.field(R.string.vossken_unlock_password, R.drawable.vossken_ic_lock, secret = true)
        private val input = field.editText!!
        private val unlock: MaterialButton = views.filled(
            getString(R.string.vossken_unlock_action),
            R.drawable.vossken_ic_lock_open,
            ::withPassword,
        )
        private val biometric: MaterialButton =
            views.outlined(getString(biometrics.action), biometrics.icon, ::withBiometrics)

        fun show() {
            biometric.visibility =
                if (gate.gate == Results.Gate.READY) View.VISIBLE else View.GONE
            if (gate.gate == Results.Gate.PASSWORD) showNotice(gate.reason)
            input.setOnEditorActionListener { _, _, _ ->
                withPassword()
                true
            }
            show(
                views.column(
                    views.header(getString(R.string.vossken_unlock_title), reason),
                    notice,
                    field,
                ),
                views.stacked(unlock, biometric),
            )
            // With biometrics the keyboard would only cover the button.
            if (gate.gate != Results.Gate.READY) input.requestFocus()
        }

        private fun showNotice(reason: String) {
            biometric.visibility = View.GONE
            notice.text = biometrics.notice(this@SheetActivity, reason) ?: return
            notice.visibility = View.VISIBLE
        }

        private fun setBusy(busy: Boolean) {
            unlock.isEnabled = !busy
            unlock.setText(
                if (busy) R.string.vossken_unlock_running else R.string.vossken_unlock_action,
            )
            biometric.isEnabled = !busy
            field.isEnabled = !busy
        }

        private fun withPassword() {
            val typed = input.text
            if (typed.isNullOrEmpty() || !unlock.isEnabled) return
            val password = Requests.utf8(typed)
            typed.clear()
            field.error = null
            setBusy(true)
            step({ it.unlockWithPassword(password) }, onError = { error ->
                setBusy(false)
                if (error is CoreFailure && error.code == CoreCode.WRONG_PASSWORD) {
                    field.error = getString(R.string.vossken_unlock_wrong_password)
                    input.requestFocus()
                } else {
                    fail(error)
                }
            }) { next() }
        }

        private fun withBiometrics() {
            setBusy(true)
            field.error = null
            askingBiometrics = true
            host!!.biometricUnlock(
                this@SheetActivity,
                binding,
                BiometricTexts(
                    getString(R.string.vossken_unlock_title),
                    getString(R.string.vossken_unlock_use_password),
                ),
                ::onBiometrics,
            )
        }

        private fun onBiometrics(outcome: BiometricOutcome) {
            askingBiometrics = false
            if (outcome is BiometricOutcome.Unlocked) {
                if (answered) return outcome.masterKey.fill(0)
                return step({ it.unlockWithMasterKey(outcome.masterKey) }, onError = { error ->
                    if (error is CoreFailure && error.code == CoreCode.WRONG_PASSWORD) {
                        onBiometrics(BiometricOutcome.Changed)
                    } else {
                        fail(error)
                    }
                }) { next() }
            }
            setBusy(false)
            when (outcome) {
                BiometricOutcome.Lockout -> {
                    showNotice("lockout")
                    step({ it.noteBiometric("lockout") }) {}
                }
                BiometricOutcome.Changed -> {
                    showNotice("changed")
                    step({
                        host?.biometricDelete(applicationContext)
                        it.noteBiometric("changed")
                    }) {}
                }
                BiometricOutcome.Failed ->
                    field.error = getString(R.string.vossken_unlock_not_confirmed)
                else -> Unit
            }
            input.requestFocus()
        }
    }
}
