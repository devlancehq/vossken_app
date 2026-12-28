package com.vossken.files

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.IOException
import java.util.UUID
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * File pickers over the Storage Access Framework, which needs no permission.
 * Copies get a fixed name, never the document's own. A file read in place is
 * handed over as `fd:<n>`: this plugin owns the descriptor and closes it in
 * [endRead]. Errors carry only a code, and nothing is logged.
 */
class VosskenFilesPlugin :
    FlutterPlugin, ActivityAware, FilesHostApi, PluginRegistry.ActivityResultListener {

    private var resolver: ContentResolver? = null
    private var binding: ActivityPluginBinding? = null
    private var pending: Pair<Int, CompletableDeferred<Uri?>>? = null

    /** The one picked export (import from other apps): its document and, while read, its fd. */
    private class PickedDoc(val handle: String, val uri: Uri, val canDelete: Boolean) {
        var pfd: ParcelFileDescriptor? = null

        fun closeRead() {
            try {
                pfd?.close()
            } catch (_: IOException) {
                // Already closed / provider gone: nothing to release.
            }
            pfd = null
        }
    }

    private var export: PickedDoc? = null

    // --- Flutter / activity lifecycle ---------------------------------------------------------

    override fun onAttachedToEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        resolver = flutterBinding.applicationContext.contentResolver
        FilesHostApi.setUp(flutterBinding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(flutterBinding: FlutterPlugin.FlutterPluginBinding) {
        FilesHostApi.setUp(flutterBinding.binaryMessenger, null)
        export?.closeRead()
        export = null
        resolver = null
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) = attach(b)

    // The picker's result arrives at the recreated activity: keep waiting.
    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = attach(b)

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() {
        detach()
        // The activity is gone for good: no result will come.
        pending?.second?.complete(null)
    }

    private fun attach(b: ActivityPluginBinding) {
        binding = b
        b.addActivityResultListener(this)
    }

    private fun detach() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        val (code, result) = pending ?: return false
        if (code != requestCode) return false
        result.complete(if (resultCode == Activity.RESULT_OK) data?.data else null)
        return true
    }

    // --- Host API ---------------------------------------------------------------------------------

    override suspend fun saveCopy(sourcePath: String, suggestedName: String, mimeType: String): Boolean {
        val source = File(sourcePath)
        if (!source.isFile) throw error("failed")
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mimeType)
            .putExtra(Intent.EXTRA_TITLE, suggestedName)
        val uri = pick(intent, REQUEST_SAVE) ?: return false
        val cr = resolver ?: throw error("unavailable")
        withContext(Dispatchers.IO) {
            try {
                val out = cr.openOutputStream(uri, "w") ?: throw IOException()
                out.use { o -> source.inputStream().use { it.copyTo(o) } }
            } catch (_: Exception) {
                try {
                    DocumentsContract.deleteDocument(cr, uri)
                } catch (_: Exception) {
                    // The provider may not allow deleting; nothing more we can do.
                }
                throw error("failed")
            }
        }
        return true
    }

    override suspend fun pickCopy(destinationDirectory: String, maxBytes: Long): PickedCopyMessage? {
        val dir = File(destinationDirectory)
        if (!dir.isDirectory || maxBytes <= 0) throw error("failed")
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        val uri = pick(intent, REQUEST_OPEN) ?: return null
        val cr = resolver ?: throw error("unavailable")
        val target = File(dir, PICKED_NAME)
        val name = withContext(Dispatchers.IO) {
            try {
                val input = cr.openInputStream(uri) ?: throw IOException()
                input.use { BoundedCopy.intoFile(it, target, maxBytes) }
            } catch (_: TooLargeException) {
                throw error("tooLarge")
            } catch (_: Exception) {
                throw error("failed")
            }
            displayName(cr, uri)
        }
        return PickedCopyMessage(target.absolutePath, name)
    }

    // --- Import from other apps: read in place --------------------------------------------------

    override suspend fun pickInPlace(): PickedFileMessage? {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        val uri = pick(intent, REQUEST_EXPORT) ?: return null
        val cr = resolver ?: throw error("unavailable")
        val (canDelete, name) = withContext(Dispatchers.IO) { supportsDelete(cr, uri) to displayName(cr, uri) }
        export?.closeRead()
        val doc = PickedDoc(UUID.randomUUID().toString(), uri, canDelete)
        export = doc
        return PickedFileMessage(doc.handle, name, canDelete)
    }

    override suspend fun beginRead(handle: String): String {
        val doc = picked(handle)
        val cr = resolver ?: throw error("unavailable")
        doc.closeRead()
        val pfd = withContext(Dispatchers.IO) {
            try {
                cr.openFileDescriptor(doc.uri, "r")
            } catch (_: Exception) {
                null
            }
        } ?: throw error("failed")
        doc.pfd = pfd
        return "fd:${pfd.fd}"
    }

    override fun endRead(handle: String) {
        export?.takeIf { it.handle == handle }?.closeRead()
    }

    override suspend fun delete(handle: String): Boolean {
        val doc = picked(handle)
        if (!doc.canDelete) return false
        doc.closeRead()
        val cr = resolver ?: throw error("unavailable")
        return withContext(Dispatchers.IO) {
            try {
                DocumentsContract.deleteDocument(cr, doc.uri)
            } catch (_: Exception) {
                false
            }
        }
    }

    override fun release(handle: String) {
        val doc = export ?: return
        if (doc.handle != handle) return
        doc.closeRead()
        export = null
    }

    private fun picked(handle: String): PickedDoc =
        export?.takeIf { it.handle == handle } ?: throw error("failed")

    /** The name the provider shows (no folder); any failure → "file". Never logged. */
    private fun displayName(cr: ContentResolver, uri: Uri): String = try {
        cr.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst()) c.getString(0) else null
        }
    } catch (_: Exception) {
        null
    }?.takeIf { it.isNotBlank() } ?: "file"

    /** Whether the provider allows deleting. False if it can't be asked. */
    private fun supportsDelete(cr: ContentResolver, uri: Uri): Boolean = try {
        cr.query(uri, arrayOf(DocumentsContract.Document.COLUMN_FLAGS), null, null, null)?.use { c ->
            c.moveToFirst() &&
                (c.getInt(0) and DocumentsContract.Document.FLAG_SUPPORTS_DELETE) != 0
        } ?: false
    } catch (_: Exception) {
        false
    }

    /** Starts [intent] and waits for its document URI; `null` = cancelled. One at a time. */
    private suspend fun pick(intent: Intent, requestCode: Int): Uri? {
        val activity = binding?.activity ?: throw error("unavailable")
        if (pending != null) throw error("busy")
        val result = CompletableDeferred<Uri?>()
        pending = requestCode to result
        try {
            activity.startActivityForResult(intent, requestCode)
            return result.await()
        } catch (_: ActivityNotFoundException) {
            throw error("unavailable") // no documents UI on this device
        } finally {
            pending = null
        }
    }

    private fun error(code: String) = FlutterError(code)

    companion object {
        // Below 0x10000: FlutterFragmentActivity only allows 16-bit request codes.
        private const val REQUEST_SAVE = 0x5631
        private const val REQUEST_OPEN = 0x5632
        private const val REQUEST_EXPORT = 0x5633

        /** Name of the private copy; the picked document's own name is never used. */
        const val PICKED_NAME = "picked-backup"
    }
}
