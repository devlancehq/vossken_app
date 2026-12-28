package com.vossken.scan

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.WindowManager
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageButton
import android.widget.LinearLayout
import android.widget.TextView
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import androidx.lifecycle.LifecycleRegistry
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * The full-screen scanner, always protected from screen capture. Each frame is
 * decoded here and zeroed. Only the first decoded text goes back, through
 * [ScanBridge]. It closes when the screen turns off.
 */
class ScanActivity : Activity(), LifecycleOwner {
    private val registry = LifecycleRegistry(this)
    override val lifecycle: Lifecycle get() = registry

    private var analysis: ExecutorService? = null
    private var provider: ProcessCameraProvider? = null
    private val done = AtomicBoolean(false)

    private val screenOff = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_OFF) finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        registry.currentState = Lifecycle.State.CREATED
        if (!ScanBridge.isOpen) {
            // Restored by the system without a waiting scan: nothing to answer.
            finish()
            return
        }
        ScanBridge.attach(this)
        registerReceiver(screenOff, IntentFilter(Intent.ACTION_SCREEN_OFF))
        setContentView(layout())
        startCamera()
    }

    override fun onStart() {
        super.onStart()
        registry.currentState = Lifecycle.State.STARTED
    }

    override fun onResume() {
        super.onResume()
        registry.currentState = Lifecycle.State.RESUMED
    }

    override fun onPause() {
        registry.currentState = Lifecycle.State.STARTED
        super.onPause()
    }

    override fun onStop() {
        registry.currentState = Lifecycle.State.CREATED
        super.onStop()
    }

    override fun onDestroy() {
        registry.currentState = Lifecycle.State.DESTROYED
        provider?.unbindAll()
        provider = null
        analysis?.shutdownNow()
        analysis = null
        try {
            unregisterReceiver(screenOff)
        } catch (_: IllegalArgumentException) {
            // Never registered (finished in onCreate).
        }
        ScanBridge.detach(this)
        super.onDestroy()
    }

    private fun dp(v: Float) =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v, resources.displayMetrics).toInt()

    private lateinit var finder: View
    private lateinit var details: View
    private lateinit var torch: ImageButton

    private fun layout(): View {
        val root = FrameLayout(this)
        root.setBackgroundColor(Color.BLACK)
        val surface = SurfaceView(this)
        preview = surface
        root.addView(surface, FrameLayout.LayoutParams(0, 0, Gravity.CENTER))
        val shade = FinderShade(this)
        root.addView(shade)

        val top = LinearLayout(this).apply {
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(4f), dp(8f), dp(4f), dp(8f))
        }
        val icon = LinearLayout.LayoutParams(dp(48f), dp(48f))
        top.addView(iconButton(R.drawable.scan_close, extra(EXTRA_CLOSE)) { finish() }, icon)
        top.addView(
            label(extra(EXTRA_TITLE), 22f).apply {
                gravity = Gravity.START
                setPadding(dp(12f), 0, dp(12f), 0)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) isAccessibilityHeading = true
            },
            LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f),
        )
        torch = iconButton(R.drawable.scan_torch, extra(EXTRA_TORCH)) { toggleTorch() }
        torch.visibility = View.INVISIBLE
        top.addView(torch, icon)

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(40f), 0, dp(40f), 0)
        }
        finder = View(this)
        content.addView(finder, LinearLayout.LayoutParams(dp(260f), dp(260f)))
        content.addView(
            label(extra(EXTRA_HINT), 16f),
            LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply { topMargin = dp(24f) },
        )
        details = label(extra(EXTRA_DETAILS), 12f).apply { alpha = 0.7f }
        content.addView(
            details,
            LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply { topMargin = dp(24f) },
        )

        val instead = label(extra(EXTRA_INSTEAD), 16f).apply {
            background = RippleDrawable(
                ColorStateList.valueOf(0x33FFFFFF),
                GradientDrawable().apply {
                    setStroke(dp(1f), Color.WHITE)
                    cornerRadius = dp(28f).toFloat()
                },
                GradientDrawable().apply {
                    setColor(Color.WHITE)
                    cornerRadius = dp(28f).toFloat()
                },
            )
            setCompoundDrawablesRelativeWithIntrinsicBounds(R.drawable.scan_keyboard, 0, 0, 0)
            compoundDrawablePadding = dp(8f)
            minHeight = dp(56f)
            setPadding(dp(24f), dp(8f), dp(24f), dp(8f))
            isFocusable = true
            setOnClickListener { finish() }
            accessibilityDelegate = object : View.AccessibilityDelegate() {
                override fun onInitializeAccessibilityNodeInfo(
                    host: View,
                    info: AccessibilityNodeInfo,
                ) {
                    super.onInitializeAccessibilityNodeInfo(host, info)
                    info.className = Button::class.java.name
                }
            }
        }

        val overlay = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            fitsSystemWindows = true
        }
        overlay.addView(top, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
        overlay.addView(content, LinearLayout.LayoutParams(MATCH_PARENT, 0, 1f))
        overlay.addView(
            instead,
            LinearLayout.LayoutParams(WRAP_CONTENT, WRAP_CONTENT).apply {
                setMargins(dp(16f), dp(16f), dp(16f), dp(24f))
            },
        )
        root.addView(overlay)
        root.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ ->
            fitPreview()
            fitFinder(root.height)
            shade.show(finder)
        }
        return root
    }

    /** Leaves room for the texts on small screens and in landscape. */
    private fun fitFinder(height: Int) {
        val side = minOf(dp(260f), (height * 0.4f).toInt())
        val lp = finder.layoutParams
        val shown = if (height < dp(480f)) View.GONE else View.VISIBLE
        if (lp.height == side && details.visibility == shown) return
        lp.width = side
        lp.height = side
        finder.post {
            details.visibility = shown
            finder.layoutParams = lp
        }
    }

    private fun extra(name: String) = intent.getStringExtra(name).orEmpty()

    private fun label(content: String, size: Float) = TextView(this).apply {
        text = content
        setTextColor(Color.WHITE)
        textSize = size
        gravity = Gravity.CENTER
    }

    private fun iconButton(image: Int, description: String, onClick: () -> Unit) =
        ImageButton(this).apply {
            setImageResource(image)
            contentDescription = description
            background = RippleDrawable(ColorStateList.valueOf(0x33FFFFFF), null, null)
            setOnClickListener { onClick() }
        }

    private var camera: Camera? = null

    private fun toggleTorch() {
        val camera = camera ?: return
        val isOn = !torch.isSelected
        camera.cameraControl.enableTorch(isOn)
        torch.isSelected = isOn
        torch.setColorFilter(if (isOn) FinderShade.ACCENT else Color.WHITE)
    }

    private fun startCamera() {
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener({
            if (isFinishing || isDestroyed) return@addListener
            try {
                val p = future.get()
                provider = p
                val preview = Preview.Builder().build().also {
                    it.setSurfaceProvider(mainExecutor) { request -> provideSurface(request) }
                }
                val executor = Executors.newSingleThreadExecutor()
                analysis = executor
                val analyzer = ImageAnalysis.Builder()
                    .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                    .build()
                analyzer.setAnalyzer(executor, ::analyze)
                p.unbindAll()
                val bound =
                    p.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA, preview, analyzer)
                camera = bound
                if (bound.cameraInfo.hasFlashUnit()) torch.visibility = View.VISIBLE
            } catch (_: Exception) {
                // No back camera / camera in use / provider failed: plain "failed", no details.
                deliver(ScanOutcome.Failed(if (hasCamera()) "failed" else "unavailable"))
            }
        }, mainExecutor)
    }

    // --- Preview on a plain SurfaceView (no camera-view) --------------------------------------
    // The system rotates a SurfaceView's buffers to the display; the view is sized to cover the
    // screen at the frame's aspect ratio (centre crop), like PreviewView's FILL_CENTER.

    private var preview: SurfaceView? = null
    private var frameSize: android.util.Size? = null
    private var sensorRotation = 0

    private fun provideSurface(request: androidx.camera.core.SurfaceRequest) {
        val view = preview
        if (view == null || isFinishing) {
            request.willNotProvideSurface()
            return
        }
        frameSize = request.resolution
        sensorRotation = request.camera.cameraInfo.getSensorRotationDegrees(
            window.decorView.display?.rotation ?: android.view.Surface.ROTATION_0,
        )
        view.holder.setFixedSize(request.resolution.width, request.resolution.height)
        fitPreview()
        val give = {
            request.provideSurface(view.holder.surface, mainExecutor) { }
        }
        if (view.holder.surface.isValid) {
            give()
        } else {
            view.holder.addCallback(object : android.view.SurfaceHolder.Callback {
                override fun surfaceCreated(holder: android.view.SurfaceHolder) {
                    holder.removeCallback(this)
                    if (!isFinishing) give() else request.willNotProvideSurface()
                }
                override fun surfaceChanged(holder: android.view.SurfaceHolder, f: Int, w: Int, h: Int) {}
                override fun surfaceDestroyed(holder: android.view.SurfaceHolder) {}
            })
        }
    }

    private fun fitPreview() {
        val view = preview ?: return
        val size = frameSize ?: return
        val parent = view.parent as? View ?: return
        val pw = parent.width
        val ph = parent.height
        if (pw == 0 || ph == 0) return
        val sideways = sensorRotation % 180 != 0
        val fw = (if (sideways) size.height else size.width).toFloat()
        val fh = (if (sideways) size.width else size.height).toFloat()
        val scale = maxOf(pw / fw, ph / fh)
        val w = (fw * scale).toInt()
        val h = (fh * scale).toInt()
        val lp = view.layoutParams
        if (lp.width != w || lp.height != h) {
            lp.width = w
            lp.height = h
            view.post { view.layoutParams = lp }
        }
    }

    private fun hasCamera() = packageManager.hasSystemFeature("android.hardware.camera.any")

    private var luma = ByteArray(0)

    /** On the analysis thread; the frame never leaves this method. */
    private fun analyze(image: ImageProxy) {
        image.use {
            if (done.get()) return
            val w = it.width
            val h = it.height
            if (luma.size != w * h) {
                luma.fill(0)
                luma = ByteArray(w * h)
            }
            val plane = it.planes[0]
            try {
                QrDecoder.copyLuma(plane.buffer, plane.rowStride, plane.pixelStride, w, h, luma)
                when (val d = QrDecoder.decode(luma, w, h)) {
                    null -> {}
                    is Decoded.Text -> deliver(ScanOutcome.Text(d.text))
                    Decoded.TooLarge -> deliver(ScanOutcome.Failed("tooLarge"))
                }
            } finally {
                luma.fill(0)
            }
        }
    }

    private fun deliver(outcome: ScanOutcome) {
        if (!done.compareAndSet(false, true)) return
        runOnUiThread {
            ScanBridge.finish(outcome)
            finish()
        }
    }

    companion object {
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_HINT = "hint"
        private const val EXTRA_DETAILS = "details"
        private const val EXTRA_CLOSE = "close"
        private const val EXTRA_INSTEAD = "instead"
        private const val EXTRA_TORCH = "torch"

        fun intent(context: Context, texts: ScanTextsMessage): Intent =
            Intent(context, ScanActivity::class.java)
                .putExtra(EXTRA_TITLE, texts.title)
                .putExtra(EXTRA_HINT, texts.hint)
                .putExtra(EXTRA_DETAILS, texts.details)
                .putExtra(EXTRA_CLOSE, texts.close)
                .putExtra(EXTRA_INSTEAD, texts.instead)
                .putExtra(EXTRA_TORCH, texts.torch)
    }
}
