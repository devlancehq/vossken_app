package com.vossken.biolock

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.os.Build
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Biometric unlock on Android 11 and later. If the key was invalidated or the
 * stored data doesn't open, both are deleted. Errors carry only a code.
 */
class VosskenBiolockPlugin : FlutterPlugin, ActivityAware, BiolockHostApi {
    private var context: Context? = null
    private var store: BlobStore? = null
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        store = BlobStore(File(binding.applicationContext.noBackupFilesDir, "vossken-biolock"))
        BiolockHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        BiolockHostApi.setUp(binding.binaryMessenger, null)
        store = null
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    private val supported get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R

    private fun storeOrFail() = store ?: throw BiolockFailure(BiolockError.unavailable)

    /** Maps every failure to a code-only FlutterError. */
    private suspend fun <T> guard(body: suspend () -> T): T = try {
        body()
    } catch (e: BiolockFailure) {
        throw FlutterError(e.error.name)
    } catch (e: FlutterError) {
        throw e
    } catch (_: Exception) {
        throw FlutterError(BiolockError.unknown.name)
    }

    override suspend fun support(): SupportMessage {
        val ctx = context
        if (!supported || ctx == null) {
            return SupportMessage(AvailabilityMessage.UNAVAILABLE, KindMessage.OTHER)
        }
        val pm = ctx.packageManager
        val kind = when {
            pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT) -> KindMessage.FINGERPRINT
            pm.hasSystemFeature(PackageManager.FEATURE_FACE) -> KindMessage.FACE
            else -> KindMessage.OTHER
        }
        val manager = ctx.getSystemService(BiometricManager::class.java)
        val availability = when (manager?.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)) {
            BiometricManager.BIOMETRIC_SUCCESS -> AvailabilityMessage.AVAILABLE
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> AvailabilityMessage.NOT_ENROLLED
            else -> AvailabilityMessage.UNAVAILABLE
        }
        return SupportMessage(availability, kind)
    }

    override suspend fun isEnabled(account: String): Boolean = guard {
        supported && withContext(Dispatchers.IO) { storeOrFail().exists(account) }
    }

    override suspend fun enable(
        account: String,
        secret: ByteArray,
        binding: String,
        prompt: PromptMessage,
    ) = guard {
        try {
            if (!supported) throw BiolockFailure(BiolockError.unavailable)
            val act = activity ?: throw BiolockFailure(BiolockError.unavailable)
            val s = storeOrFail()
            withContext(Dispatchers.IO) { s.delete(account) }
            var stored = false
            try {
                val cipher = withContext(Dispatchers.IO) { BioKey.newEncryptCipher(account) }
                val authorised = withContext(Dispatchers.Main) { Prompt.authorise(act, prompt, cipher) }
                withContext(Dispatchers.IO) { s.seal(authorised, account, binding, secret) }
                stored = true
            } finally {
                if (!stored) {
                    withContext(Dispatchers.IO) {
                        runCatching { BioKey.delete(account) }
                        runCatching { s.delete(account) }
                    }
                }
            }
        } finally {
            secret.fill(0)
        }
    }

    /** KNOWN LIMIT: the returned array is serialized by the channel and can't be zeroed here. */
    override suspend fun unlock(account: String, binding: String, prompt: PromptMessage): ByteArray =
        guard {
            if (!supported) throw BiolockFailure(BiolockError.unavailable)
            val act = activity ?: throw BiolockFailure(BiolockError.unavailable)
            val s = storeOrFail()
            try {
                val sealed = withContext(Dispatchers.IO) { s.read(account) }
                val cipher = withContext(Dispatchers.IO) { BioKey.decryptCipher(account, sealed.iv) }
                val authorised = withContext(Dispatchers.Main) { Prompt.authorise(act, prompt, cipher) }
                withContext(Dispatchers.IO) { s.open(authorised, account, binding, sealed) }
            } catch (e: BiolockFailure) {
                if (e.error == BiolockError.invalidated || e.error == BiolockError.tampered) {
                    withContext(Dispatchers.IO) {
                        runCatching { BioKey.delete(account) }
                        runCatching { s.delete(account) }
                    }
                }
                throw e
            }
        }

    override suspend fun disable(account: String) = guard {
        withContext(Dispatchers.IO) {
            if (supported) BioKey.delete(account)
            storeOrFail().delete(account)
        }
    }

    override fun bootTimeMillis(): Long = System.currentTimeMillis() - SystemClock.elapsedRealtime()
}
