package com.vossken.paths

import android.content.Context
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.io.File

/**
 * The vault directory in app-private storage. The app's manifest keeps it out
 * of backups.
 */
class VosskenPathsPlugin : FlutterPlugin, PathsHostApi {
    private var context: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        PathsHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PathsHostApi.setUp(binding.binaryMessenger, null)
        context = null
    }

    override fun vaultDirectory(): String {
        val ctx = context ?: throw FlutterError("failed")
        val dir = File(ctx.filesDir, "vault")
        if (!dir.isDirectory && !dir.mkdirs()) throw FlutterError("failed")
        return dir.absolutePath
    }

    override fun deviceModel(): String = Build.MODEL?.trim().orEmpty()

}
