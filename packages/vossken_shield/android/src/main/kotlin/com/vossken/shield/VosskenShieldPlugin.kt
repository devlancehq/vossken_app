package com.vossken.shield

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.ViewTreeObserver
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * Android hides the clipboard from apps without focus, so a clear that comes
 * in the background runs once the window has focus again. Before Android 13
 * the privacy cover is FLAG_SECURE, which also blocks captures.
 */
class VosskenShieldPlugin : FlutterPlugin, ActivityAware, ShieldHostApi {
    private var context: Context? = null
    private var events: ShieldFlutterApi? = null
    private var scope: CoroutineScope? = null
    private val screenOff = object : BroadcastReceiver() {
        override fun onReceive(c: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) reportSystemLocked()
        }
    }
    private var activity: Activity? = null
    private val main = Handler(Looper.getMainLooper())
    private val guard = ClipboardGuard()
    private var secureScreen = false
    private var privacyCover = false

    /** A "Clear now" / lock that couldn't read the clipboard (no focus) finishes on focus. */
    private var clearPending = false
    private val focusListener = ViewTreeObserver.OnWindowFocusChangeListener { focused ->
        if (focused && clearPending) clearPendingIfOurs()
    }

    // --- Flutter / activity lifecycle ---------------------------------------------------------

    override fun onAttachedToEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        val c = flutterBinding.applicationContext
        context = c
        ShieldHostApi.setUp(flutterBinding.binaryMessenger, this)
        events = ShieldFlutterApi(flutterBinding.binaryMessenger)
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        // A protected system broadcast: no other app can send it. NOT_EXPORTED on 13+ anyway.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            c.registerReceiver(screenOff, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            c.registerReceiver(screenOff, filter)
        }
    }

    override fun onDetachedFromEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        try {
            context?.unregisterReceiver(screenOff)
        } catch (_: IllegalArgumentException) {
            // Not registered: nothing to undo.
        }
        scope?.cancel()
        scope = null
        events = null
        ShieldHostApi.setUp(flutterBinding.binaryMessenger, null)
        context = null
    }

    private fun reportSystemLocked() {
        val api = events ?: return
        scope?.launch {
            try {
                api.onSystemLocked()
            } catch (_: Exception) {
                // Dart isn't listening (no vault session yet): nothing to lock.
            }
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) = attach(binding.activity)

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        attach(binding.activity)

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() = detach()

    private fun attach(a: Activity) {
        activity = a
        a.window.decorView.viewTreeObserver.addOnWindowFocusChangeListener(focusListener)
        applyWindowFlags()
    }

    private fun detach() {
        activity?.window?.decorView?.viewTreeObserver?.let {
            if (it.isAlive) it.removeOnWindowFocusChangeListener(focusListener)
        }
        activity = null
    }

    // --- Clipboard ------------------------------------------------------------------------------

    /** Android can't expire a clip, so [expirySeconds] is ignored. */
    override fun copySensitive(value: ByteArray, expirySeconds: Long?) {
        try {
            val cm = clipboard() ?: throw failed()
            // The label is a random per-copy marker: "still ours?" checks it, never the text.
            val marker = guard.arm()
            clearPending = false
            // KNOWN LIMIT: ClipData needs a CharSequence; this String can't be wiped.
            val clip = ClipData.newPlainText(marker, String(value, Charsets.UTF_8))
            clip.description.extras = PersistableBundle().apply {
                putBoolean(sensitiveExtraKey(), true)
            }
            cm.setPrimaryClip(clip)
        } catch (e: FlutterError) {
            throw e
        } catch (_: Exception) {
            throw failed()
        } finally {
            value.fill(0)
        }
    }

    override fun clearClipboardIfOurs() {
        val cm = clipboard() ?: throw failed()
        val readable = activity?.hasWindowFocus() == true
        when (guard.check(cm.primaryClipDescription?.label, readable)) {
            ClipboardGuard.Verdict.OURS -> {
                clear(cm)
                guard.forget()
                clearPending = false
            }
            ClipboardGuard.Verdict.NOT_OURS -> {
                guard.forget()
                clearPending = false
            }
            // Can't read it (no focus, e.g. locking in the background): retry on focus.
            ClipboardGuard.Verdict.UNKNOWN -> clearPending = true
        }
    }

    private fun clearPendingIfOurs() {
        try {
            clearClipboardIfOurs()
        } catch (_: Exception) {
            // Best effort on focus: nothing to report to.
        }
    }

    private fun clipboard() =
        context?.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager

    private fun clear(cm: ClipboardManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            cm.clearPrimaryClip()
        } else {
            cm.setPrimaryClip(ClipData.newPlainText("", ""))
        }
    }

    private fun sensitiveExtraKey(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ClipDescription.EXTRA_IS_SENSITIVE
        } else {
            "android.content.extra.IS_SENSITIVE"
        }

    // --- Screen capture / privacy cover ---------------------------------------------------------

    override fun setSecureScreen(enabled: Boolean) {
        activity ?: throw failed()
        secureScreen = enabled
        applyWindowFlags()
    }

    // Android has no capture detection we rely on; FLAG_SECURE blocks capture instead.
    override fun isScreenCaptured(): Boolean = false

    override fun setPrivacyCover(enabled: Boolean) {
        activity ?: throw failed()
        privacyCover = enabled
        applyWindowFlags()
    }

    override fun privacyCoverBlocksCapture(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU

    private fun applyWindowFlags() {
        val a = activity ?: return
        val coverByFlag = privacyCover && Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU
        if (secureScreen || coverByFlag) {
            a.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            a.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            a.setRecentsScreenshotEnabled(!privacyCover)
        }
    }

    private fun failed() = FlutterError("failed")
}
