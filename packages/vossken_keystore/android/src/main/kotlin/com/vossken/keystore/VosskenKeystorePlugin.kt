package com.vossken.keystore

import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Secrets wrapped by an Android Keystore key, in a directory that is never
 * backed up. Errors carry only a code.
 */
class VosskenKeystorePlugin : FlutterPlugin, KeystoreHostApi {
    private var store: WrappedSecretStore? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val dir = File(binding.applicationContext.noBackupFilesDir, "vossken-keystore")
        store = WrappedSecretStore(dir) { create -> AndroidKeystoreKey.get(create) }
        KeystoreHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        KeystoreHostApi.setUp(binding.binaryMessenger, null)
        store = null
    }

    private suspend fun <T> run(body: (WrappedSecretStore) -> T): T = withContext(Dispatchers.IO) {
        val s = store ?: throw FlutterError(KeystoreError.unavailable.name)
        try {
            body(s)
        } catch (e: KeystoreFailure) {
            throw FlutterError(e.error.name)
        } catch (_: Exception) {
            // KeyStoreException, ProviderException, … : no usable Keystore on this device.
            throw FlutterError(KeystoreError.unavailable.name)
        }
    }

    override suspend fun save(account: String, secret: ByteArray) {
        try {
            run { it.save(account, secret) }
        } finally {
            secret.fill(0)
        }
    }

    /** KNOWN LIMIT: the returned array is serialized by the channel and can't be zeroed here. */
    override suspend fun read(account: String): ByteArray? = run { it.read(account) }

    /** Deletes the file; when no account is left, the wrapping key goes too. */
    override suspend fun delete(account: String) = run {
        if (!it.delete(account)) AndroidKeystoreKey.delete()
    }

    override suspend fun deleteAll() = run {
        it.deleteAll()
        AndroidKeystoreKey.delete()
    }

    // Uninstalling removes the files and the key, so there are never leftovers.
    override fun isInstallMarked(): Boolean = true

    override fun markInstall() = Unit
}
