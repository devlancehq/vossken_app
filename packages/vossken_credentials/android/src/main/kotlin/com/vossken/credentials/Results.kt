package com.vossken.credentials

/** Strict readers for the core's data. Anything unexpected is a [CoreFailure]. */
internal object Results {
    enum class Status(val wire: String) {
        OK("ok"),
        NOT_VERIFIED("notVerified"),
        EXCLUDED("excluded"),
        EXISTS("exists"),
        NEW("new"),
        UPDATE("update"),
        NOT_SUPPORTED("notSupported"),
        NO_CREDENTIAL("noCredential"),
        REFUSED("");

        companion object {
            fun of(wire: String) = entries.firstOrNull { it.wire == wire } ?: REFUSED
        }
    }

    data class VaultStatus(val vaultId: String, val deviceId: String) {
        /** What the key for biometric unlock is bound to. The app uses the same text. */
        val binding get() = "vault:$vaultId|bio-unlock|$deviceId|v1"
    }

    data class Item(
        val id: String,
        val rev: String,
        val name: String,
        val username: String,
        val location: List<String>,
        val matches: Boolean,
        val website: String = "",
        val hasCode: Boolean = false,
        /** Why it can't be used for the caller, or empty. */
        val reason: String = "",
    )

    class Items(val status: Status, val items: List<Item>)

    /** The values to fill in, if the status is ok. [website] is the one to ask about an app. */
    class Login(
        val status: Status,
        val username: String,
        val password: String,
        val code: String,
        val website: String,
        /** The app is linked by name only, and its certificate isn't known yet. */
        val isUnconfirmed: Boolean,
        /** This device saved that link. */
        val isSavedHere: Boolean,
    )

    /**
     * What saving a login would do. [replaces] says that the [items] to update
     * have a password already.
     */
    class SaveMatches(val status: Status, val items: List<Item>, val replaces: Boolean)

    data class Passkey(
        val itemId: String,
        val fieldId: String,
        val itemName: String,
        val userName: String,
        val userDisplayName: String,
        val location: List<String>,
    )

    class Passkeys(val status: Status, val passkeys: List<Passkey>)

    /** The answer for the website, if the status is ok. */
    class Response(
        val status: Status,
        val json: String,
        /** The passkey to replace may protect data, which can't be opened without it. */
        val losesData: Boolean = false,
    )

    enum class Gate { OFF, READY, PASSWORD }

    class BiometricGate(val gate: Gate, val reason: String)

    private inline fun <T> strict(read: () -> T): T = try {
        read()
    } catch (_: JsonException) {
        throw CoreFailure(CoreCode.INTERNAL)
    }

    fun handle(data: Any?): Long = strict {
        JsonObject.of(data).long("handle").also { if (it <= 0) throw JsonException() }
    }

    fun vaultStatus(data: Any?): VaultStatus = strict {
        val status = JsonObject.of(data)
        VaultStatus(status.string("vaultId"), status.string("deviceId"))
    }

    fun items(data: Any?): Items = strict {
        val result = JsonObject.of(data)
        Items(
            Status.of(result.string("status")),
            result.list("items").map {
                val item = JsonObject.of(it)
                Item(
                    id = item.string("itemId"),
                    rev = item.string("rev"),
                    name = item.string("name"),
                    username = item.stringOr("username", ""),
                    location = item.strings("location"),
                    matches = item.bool("matches"),
                    website = item.stringOr("website", ""),
                    hasCode = item.bool("hasTotp"),
                    reason = item.stringOr("reason", ""),
                )
            },
        )
    }

    fun login(data: Any?): Login = strict {
        val result = JsonObject.of(data)
        Login(
            Status.of(result.string("status")),
            username = result.stringOr("username", ""),
            password = result.stringOr("password", ""),
            code = result.stringOr("totp", ""),
            website = result.stringOr("domain", ""),
            isUnconfirmed = result.stringOr("app", "") == "pending",
            isSavedHere = result.boolOr("savedHere", false),
        )
    }

    fun saveMatches(data: Any?): SaveMatches = strict {
        val found = items(data)
        SaveMatches(found.status, found.items, JsonObject.of(data).boolOr("replaces", false))
    }

    fun saved(data: Any?): Status = strict {
        Status.of(JsonObject.of(data).string("status"))
    }

    fun passkeys(data: Any?): Passkeys = strict {
        val result = JsonObject.of(data)
        Passkeys(
            Status.of(result.string("status")),
            result.list("passkeys").map {
                val passkey = JsonObject.of(it)
                Passkey(
                    itemId = passkey.string("itemId"),
                    fieldId = passkey.string("fieldId"),
                    itemName = passkey.string("itemName"),
                    userName = passkey.stringOr("userName", ""),
                    userDisplayName = passkey.stringOr("userDisplayName", ""),
                    location = passkey.strings("location"),
                )
            },
        )
    }

    fun response(data: Any?): Response = strict {
        val result = JsonObject.of(data)
        val status = Status.of(result.string("status"))
        Response(
            status,
            if (status == Status.OK) result.string("responseJson") else "",
            losesData = result.boolOr("hasPrf", false),
        )
    }

    fun verified(data: Any?): Boolean = strict { JsonObject.of(data).bool("verified") }

    fun biometricGate(data: Any?): BiometricGate = strict {
        val result = JsonObject.of(data)
        val gate = when (result.string("gate")) {
            "ready" -> Gate.READY
            "password" -> Gate.PASSWORD
            "off" -> Gate.OFF
            else -> throw JsonException()
        }
        BiometricGate(gate, result.stringOr("reason", ""))
    }
}
