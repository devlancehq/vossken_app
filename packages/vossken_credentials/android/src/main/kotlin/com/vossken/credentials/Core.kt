package com.vossken.credentials

/** Reads the core's answers. Anything malformed counts as [CoreCode.INTERNAL]. */
internal object Envelope {
    fun data(bytes: ByteArray?): Any? {
        if (bytes == null) throw CoreFailure(CoreCode.INTERNAL)
        val root = try {
            JsonObject.of(Json.parse(bytes))
        } catch (_: JsonException) {
            throw CoreFailure(CoreCode.INTERNAL)
        } finally {
            bytes.fill(0)
        }
        when (root.map["ok"]) {
            true -> return root.map["data"]
            false -> {
                val code = try {
                    root.obj("error").string("code")
                } catch (_: JsonException) {
                    throw CoreFailure(CoreCode.INTERNAL)
                }
                throw CoreFailure(CoreCode.of(code))
            }
            else -> throw CoreFailure(CoreCode.INTERNAL)
        }
    }
}

/** The core's error codes. Unknown ones become [INTERNAL]. */
internal enum class CoreCode {
    INVALID_HANDLE, INVALID_ARGUMENT, LOCKED, WRONG_PASSWORD, TAMPERED, NOT_FOUND, IO_ERROR,
    INTERNAL, CONFLICT;

    companion object {
        fun of(code: String): CoreCode = entries.firstOrNull { it.name == code } ?: INTERNAL
    }
}

internal class CoreFailure(val code: CoreCode) : Exception(code.name)

/** The bridge in src/main/cpp. */
internal object LibVossken {
    const val CALL_CANDIDATES = 0
    const val CALL_FILL = 1
    const val CALL_PASSKEY_CREATE = 2
    const val CALL_PASSKEY_LIST = 3
    const val CALL_PASSKEY_GET = 4
    const val CALL_SAVE_MATCHES = 5
    const val CALL_SAVE = 6
    const val CALL_ASSET_LINKS = 7
    const val CALL_BIOMETRIC_RULES = 8

    private const val ABI = 1L

    @Volatile
    private var state: Boolean? = null

    /** Loads the library once. False if it is missing or has another version. */
    @Synchronized
    fun ready(): Boolean {
        state?.let { return it }
        val ok = try {
            System.loadLibrary("vossken_credentials_jni")
            nativeLoad() && JsonObject.of(Envelope.data(nativeVersion())).long("abi") == ABI
        } catch (_: Throwable) {
            false
        }
        state = ok
        return ok
    }

    external fun nativeLoad(): Boolean
    external fun nativeVersion(): ByteArray?
    external fun nativeOpen(path: ByteArray): ByteArray?
    external fun nativeStatus(handle: Long): ByteArray?
    external fun nativeUnlock(handle: Long, password: ByteArray, secretKey: ByteArray): ByteArray?
    external fun nativeUnlockWithMasterKey(handle: Long, masterKey: ByteArray, secretKey: ByteArray): ByteArray?
    external fun nativeLock(handle: Long): ByteArray?
    external fun nativeClose(handle: Long): ByteArray?
    external fun nativeCall(fn: Int, handle: Long, request: ByteArray): ByteArray?
}

/**
 * The core's calls. They block, so never call them on the main thread. Byte
 * arrays that are passed in are zeroed.
 */
internal interface Core {
    fun open(path: String): Long
    fun status(handle: Long): Results.VaultStatus
    fun unlock(handle: Long, password: ByteArray, secretKey: ByteArray)
    fun unlockWithMasterKey(handle: Long, masterKey: ByteArray, secretKey: ByteArray)
    fun lock(handle: Long)
    fun close(handle: Long)
    fun call(fn: Int, handle: Long, request: ByteArray): Any?
}

internal object NativeCore : Core {
    private fun check() {
        if (!LibVossken.ready()) throw CoreFailure(CoreCode.INTERNAL)
    }

    override fun open(path: String): Long {
        check()
        if (path.contains('\u0000')) throw CoreFailure(CoreCode.INVALID_ARGUMENT)
        val data = Envelope.data(LibVossken.nativeOpen(path.toByteArray(Charsets.UTF_8)))
        return Results.handle(data)
    }

    override fun status(handle: Long): Results.VaultStatus {
        check()
        return Results.vaultStatus(Envelope.data(LibVossken.nativeStatus(handle)))
    }

    override fun unlock(handle: Long, password: ByteArray, secretKey: ByteArray) {
        try {
            check()
            Envelope.data(LibVossken.nativeUnlock(handle, password, secretKey))
        } finally {
            password.fill(0)
            secretKey.fill(0)
        }
    }

    override fun unlockWithMasterKey(handle: Long, masterKey: ByteArray, secretKey: ByteArray) {
        try {
            check()
            Envelope.data(LibVossken.nativeUnlockWithMasterKey(handle, masterKey, secretKey))
        } finally {
            masterKey.fill(0)
            secretKey.fill(0)
        }
    }

    override fun lock(handle: Long) {
        check()
        Envelope.data(LibVossken.nativeLock(handle))
    }

    override fun close(handle: Long) {
        check()
        Envelope.data(LibVossken.nativeClose(handle))
    }

    override fun call(fn: Int, handle: Long, request: ByteArray): Any? = try {
        check()
        Envelope.data(LibVossken.nativeCall(fn, handle, request))
    } finally {
        request.fill(0)
    }
}
