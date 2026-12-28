package com.vossken.scan

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CompletableDeferred

/**
 * Asks for the camera if needed, then shows [ScanActivity]. Errors carry only
 * a code, and nothing is logged.
 */
class VosskenScanPlugin :
    FlutterPlugin, ActivityAware, ScanHostApi, PluginRegistry.RequestPermissionsResultListener {

    private var binding: ActivityPluginBinding? = null
    private var permission: CompletableDeferred<Boolean>? = null

    override fun onAttachedToEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        ScanHostApi.setUp(flutterBinding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        ScanHostApi.setUp(flutterBinding.binaryMessenger, null)
        ScanBridge.close()
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) = attach(b)

    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = attach(b)

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() {
        detach()
        // Gone for good (not a rotation): a permission prompt can't answer any more.
        permission?.complete(false)
        ScanBridge.close()
    }

    private fun attach(b: ActivityPluginBinding) {
        binding = b
        b.addRequestPermissionsResultListener(this)
    }

    private fun detach() {
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
    }

    override suspend fun scan(texts: ScanTextsMessage): String? {
        val activity = binding?.activity ?: throw FlutterError("unavailable")
        if (ScanBridge.isOpen || permission != null) throw FlutterError("busy")
        if (!activity.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)) {
            throw FlutterError("unavailable")
        }
        if (!hasPermission(activity) && !askPermission(activity)) throw FlutterError("denied")

        val result = CompletableDeferred<ScanOutcome>()
        ScanBridge.begin { result.complete(it) }
        activity.startActivity(ScanActivity.intent(activity, texts))
        return when (val outcome = result.await()) {
            is ScanOutcome.Text -> outcome.text
            ScanOutcome.Closed -> null
            is ScanOutcome.Failed -> throw FlutterError(outcome.code)
        }
    }

    override suspend fun scanScreen(): List<String>? = throw FlutterError("unavailable")

    override suspend fun scanImage(): List<String>? = throw FlutterError("unavailable")

    override fun close() = ScanBridge.close()

    private fun hasPermission(a: Activity) =
        a.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    private suspend fun askPermission(a: Activity): Boolean {
        val asked = CompletableDeferred<Boolean>()
        permission = asked
        try {
            a.requestPermissions(arrayOf(Manifest.permission.CAMERA), REQUEST_CAMERA)
            return asked.await()
        } finally {
            permission = null
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CAMERA) return false
        permission?.complete(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        return true
    }

    private companion object {
        // Any value of our own below 0x10000 (Activity.requestPermissions).
        const val REQUEST_CAMERA = 0x5C4
    }
}
