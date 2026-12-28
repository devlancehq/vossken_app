package com.vossken.credentials

import java.nio.CharBuffer
import java.util.Base64

/** Files of this device next to the vault's folder. */
internal data class DeviceFiles(
    val assetLinksCache: String,
    val lastUsed: String,
    val biometricState: String,
    /** Which app links were saved here before the app was checked. */
    val savedLinks: String,
)

/** Where a new passkey or login goes. */
internal sealed interface Target {
    data class Item(val id: String, val rev: String) : Target
    data class NewItem(val name: String) : Target
}

/** The requests that the core library takes, as JSON. */
internal object Requests {
    private fun json(value: Map<String, Any?>): ByteArray =
        Json.encode(value).toByteArray(Charsets.UTF_8)

    private fun onVault(files: DeviceFiles, request: Map<String, Any?>): ByteArray = json(
        mapOf(
            "assetLinksCache" to files.assetLinksCache,
            "lastUsed" to files.lastUsed,
            "savedLinks" to files.savedLinks,
            "request" to request,
        ),
    )

    fun candidates(files: DeviceFiles, caller: Caller) =
        onVault(files, mapOf("caller" to caller.toJson()))

    /**
     * [anyway] is the user's choice for an app that couldn't be checked, and
     * [remember] links the app to the item then.
     */
    fun fill(
        files: DeviceFiles,
        caller: Caller,
        itemId: String,
        wantsCode: Boolean,
        anyway: Boolean,
        remember: Boolean,
    ) = onVault(
        files,
        mapOf(
            "caller" to caller.toJson(),
            "itemId" to itemId,
            "wantTotp" to wantsCode,
            "fillAnyway" to anyway,
            "rememberApp" to remember,
        ),
    )

    fun saveMatches(files: DeviceFiles, caller: Caller, username: String, password: String) =
        onVault(files, login(caller, username, password))

    fun save(
        files: DeviceFiles,
        caller: Caller,
        username: String,
        password: String,
        target: Target,
    ) = onVault(files, login(caller, username, password) + target.toJson())

    private fun login(caller: Caller, username: String, password: String) = mapOf(
        "caller" to caller.toJson(),
        "username" to username,
        "password" to password,
    )

    private fun Target.toJson(): Map<String, Any?> = when (this) {
        is Target.Item -> mapOf("itemId" to id, "rev" to rev)
        is Target.NewItem -> mapOf("newItemName" to name)
    }

    fun passkeyCreate(
        files: DeviceFiles,
        caller: Caller,
        options: String,
        target: Target,
        replace: Boolean,
    ) = onVault(
        files,
        buildMap {
            put("caller", caller.toJson())
            put("options", options)
            putAll(target.toJson())
            if (replace) put("replace", true)
        },
    )

    fun passkeyList(files: DeviceFiles, caller: Caller, options: String) =
        onVault(files, mapOf("caller" to caller.toJson(), "options" to options))

    fun passkeyGet(
        files: DeviceFiles,
        caller: Caller,
        options: String,
        passkey: Results.Passkey,
        clientDataHash: ByteArray,
    ) = onVault(
        files,
        mapOf(
            "caller" to caller.toJson(),
            "options" to options,
            "itemId" to passkey.itemId,
            "fieldId" to passkey.fieldId,
            "clientDataHash" to
                Base64.getUrlEncoder().withoutPadding().encodeToString(clientDataHash),
        ),
    )

    fun assetLinks(files: DeviceFiles, host: String, app: Caller.App, userAgent: String) = json(
        mapOf(
            "cachePath" to files.assetLinksCache,
            "host" to host,
            "package" to app.packageName,
            "certs" to app.certs,
            "userAgent" to userAgent,
        ),
    )

    fun biometricRules(
        op: String,
        files: DeviceFiles,
        enabled: Boolean,
        available: Boolean,
        bootMs: Long,
        nowMs: Long,
    ) = json(
        mapOf(
            "op" to op,
            "statePath" to files.biometricState,
            "enabled" to enabled,
            "available" to available,
            "bootMs" to bootMs,
            "nowMs" to nowMs,
        ),
    )

    /** `Vossken/<version>` with only the characters that the core accepts. */
    fun userAgent(version: String?): String {
        val clean = version.orEmpty()
            .takeWhile { it in 'a'..'z' || it in 'A'..'Z' || it in '0'..'9' || it in ".-+" }
            .take(32)
        return "Vossken/" + clean.ifEmpty { "0" }
    }

    /** The UTF-8 bytes of a secret, without a String in between. */
    fun utf8(chars: CharSequence): ByteArray {
        val buffer = Charsets.UTF_8.newEncoder().encode(CharBuffer.wrap(chars))
        val out = ByteArray(buffer.remaining())
        buffer.get(out)
        buffer.array().fill(0)
        return out
    }
}
