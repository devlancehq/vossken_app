package com.vossken.credentials

import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import androidx.annotation.RequiresApi
import java.io.File
import java.util.concurrent.Executors

/** This device has no Secret Key that can be read. */
internal class NoSecretKey : Exception()

/**
 * A sheet's own use of the vault: it opens and unlocks the vault for one request
 * and locks it at the end, whatever the app itself does. All methods block.
 */
internal class VaultSession(
    private val context: Context,
    private val host: CredentialsHost,
    private val core: Core = NativeCore,
) {
    private val vaultFile = File(host.vaultDirectory(context), FILE_NAME).absoluteFile
    private val files = vaultFile.parentFile!!.parentFile!!.let {
        DeviceFiles(
            assetLinksCache = File(it, "assetlinks-cache.json").path,
            lastUsed = File(it, "passkeys-used.json").path,
            biometricState = File(it, "biometric.json").path,
            savedLinks = File(it, "app-links-saved.json").path,
        )
    }

    private var handle = 0L
    private var unlocked = false

    fun open(): Results.VaultStatus {
        // The core would create a missing file.
        if (!vaultFile.isFile) throw CoreFailure(CoreCode.NOT_FOUND)
        if (handle == 0L) handle = core.open(vaultFile.path)
        return core.status(handle)
    }

    /** Whether biometrics may unlock the vault now, by the same rules as in the app. */
    fun biometricGate(available: Boolean): Results.BiometricGate =
        Results.biometricGate(rules("gate", available))

    /** Notes `passwordUnlock`, `lockout` or `changed` for those rules. */
    fun noteBiometric(op: String) {
        try {
            rules(op, available = false)
        } catch (_: CoreFailure) {
            // Without the note the rules ask for the master password.
        }
    }

    private fun rules(op: String, available: Boolean): Any? {
        val enabled = try {
            host.biometricEnabled(context)
        } catch (_: Exception) {
            false
        }
        val now = System.currentTimeMillis()
        return core.call(
            LibVossken.CALL_BIOMETRIC_RULES,
            0,
            Requests.biometricRules(
                op,
                files,
                enabled,
                available,
                bootMs = now - SystemClock.elapsedRealtime(),
                nowMs = now,
            ),
        )
    }

    private fun secretKey(): ByteArray = try {
        host.readSecretKey(context)
    } catch (_: Exception) {
        null
    } ?: throw NoSecretKey()

    /** Zeroes [password]. */
    fun unlockWithPassword(password: ByteArray) {
        try {
            core.unlock(handle, password, secretKey())
        } finally {
            password.fill(0)
        }
        unlocked = true
        noteBiometric("passwordUnlock")
    }

    /** Zeroes [masterKey]. */
    fun unlockWithMasterKey(masterKey: ByteArray) {
        try {
            core.unlockWithMasterKey(handle, masterKey, secretKey())
        } finally {
            masterKey.fill(0)
        }
        unlocked = true
    }

    private fun call(function: Int, request: ByteArray): Any? {
        if (!unlocked) throw CoreFailure(CoreCode.LOCKED)
        return core.call(function, handle, request)
    }

    fun items(caller: Caller) = Results.items(
        call(LibVossken.CALL_CANDIDATES, Requests.candidates(files, caller)),
    )

    fun login(
        caller: Caller,
        itemId: String,
        wantsCode: Boolean,
        anyway: Boolean = false,
        remember: Boolean = false,
    ) = Results.login(
        call(
            LibVossken.CALL_FILL,
            Requests.fill(files, caller, itemId, wantsCode, anyway, remember),
        ),
    )

    /** Whether a typed login is new, known, or known with another password. */
    fun saveMatches(caller: Caller, username: String, password: String) = Results.saveMatches(
        call(
            LibVossken.CALL_SAVE_MATCHES,
            Requests.saveMatches(files, caller, username, password),
        ),
    )

    fun save(caller: Caller, username: String, password: String, target: Target) = Results.saved(
        call(LibVossken.CALL_SAVE, Requests.save(files, caller, username, password, target)),
    )

    fun createPasskey(caller: Caller, options: String, target: Target, replace: Boolean) =
        Results.response(
            call(
                LibVossken.CALL_PASSKEY_CREATE,
                Requests.passkeyCreate(files, caller, options, target, replace),
            ),
        )

    fun passkeys(caller: Caller, options: String) = Results.passkeys(
        call(LibVossken.CALL_PASSKEY_LIST, Requests.passkeyList(files, caller, options)),
    )

    fun sign(caller: Caller, options: String, passkey: Results.Passkey, clientDataHash: ByteArray) =
        Results.response(
            call(
                LibVossken.CALL_PASSKEY_GET,
                Requests.passkeyGet(files, caller, options, passkey, clientDataHash),
            ),
        )

    /** Whether [website] lists [app] as its own. Uses the network. */
    fun isAppOf(website: String, app: Caller.App): Boolean = try {
        Results.verified(
            core.call(
                LibVossken.CALL_ASSET_LINKS,
                0,
                Requests.assetLinks(files, website, app, userAgent()),
            ),
        )
    } catch (_: CoreFailure) {
        false
    }

    private fun userAgent() = Requests.userAgent(
        try {
            context.packageManager.getPackageInfo(context.packageName, 0).versionName
        } catch (_: Exception) {
            null
        },
    )

    fun end() {
        val open = handle
        handle = 0L
        unlocked = false
        if (open == 0L) return
        try {
            core.lock(open)
        } catch (_: CoreFailure) {
            // Closing locks too.
        }
        core.close(open)
    }

    companion object {
        const val FILE_NAME = "vossken.vault"

        @RequiresApi(Build.VERSION_CODES.R)
        fun biometricsAvailable(context: Context): Boolean =
            context.getSystemService(BiometricManager::class.java)
                ?.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) ==
                BiometricManager.BIOMETRIC_SUCCESS
    }
}

/** Runs a sheet's calls one after another and answers on the main thread. */
internal class Worker {
    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    @Volatile
    private var closed = false

    fun <T> run(task: () -> T, done: (Result<T>) -> Unit) {
        if (closed) return
        executor.execute {
            val result = try {
                Result.success(task())
            } catch (e: Exception) {
                Result.failure(e)
            }
            main.post { if (!closed) done(result) }
        }
    }

    /** Runs [last] after everything that was started, and nothing more. */
    fun close(last: () -> Unit) {
        if (closed) return
        closed = true
        executor.execute { runCatching(last) }
        executor.shutdown()
    }
}
