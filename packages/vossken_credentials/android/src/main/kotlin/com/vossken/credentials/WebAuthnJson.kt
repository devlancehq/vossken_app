package com.vossken.credentials

import java.security.MessageDigest
import java.util.Base64

/**
 * Reads requests, and builds the client data for apps, which don't bring their
 * own as browsers do. The core signs its hash.
 */
internal object WebAuthnJson {
    private val b64url = Base64.getUrlEncoder().withoutPadding()

    /** `rp.id` of PublicKeyCredentialCreationOptionsJSON, or null. */
    fun createRpId(optionsJson: String): String? = try {
        JsonObject.of(Json.parse(optionsJson)).obj("rp").map["id"] as? String
    } catch (_: JsonException) {
        null
    }

    /** `rpId` of PublicKeyCredentialRequestOptionsJSON, or null. */
    fun getRpId(optionsJson: String): String? = try {
        JsonObject.of(Json.parse(optionsJson)).map["rpId"] as? String
    } catch (_: JsonException) {
        null
    }

    /** The user name of creation options or "". */
    fun createUserName(optionsJson: String): String = try {
        val user = JsonObject.of(Json.parse(optionsJson)).obj("user")
        (user.map["name"] as? String)?.ifEmpty { null } ?: (user.map["displayName"] as? String) ?: ""
    } catch (_: JsonException) {
        ""
    }

    /**
     * clientDataJSON for [type] "webauthn.create" / "webauthn.get".
     * Null when the options carry no valid base64url challenge.
     */
    fun clientData(type: String, optionsJson: String, origin: String, packageName: String?): ByteArray? {
        val challenge = try {
            JsonObject.of(Json.parse(optionsJson)).string("challenge")
        } catch (_: JsonException) {
            return null
        }
        if (challenge.isEmpty() || !challenge.all { it.isLetterOrDigit() && it.code < 128 || it == '-' || it == '_' }) {
            return null
        }
        val m = linkedMapOf<String, Any?>("type" to type, "challenge" to challenge, "origin" to origin, "crossOrigin" to false)
        if (packageName != null) m["androidPackageName"] = packageName
        return Json.encode(m).toByteArray(Charsets.UTF_8)
    }

    fun sha256(b: ByteArray): ByteArray = MessageDigest.getInstance("SHA-256").digest(b)

    /** Replaces `response.clientDataJSON` in the core's response JSON. Bad JSON → null. */
    fun withClientData(responseJson: String, clientData: ByteArray): String? = try {
        val root = LinkedHashMap(JsonObject.of(Json.parse(responseJson)).map)
        val response = LinkedHashMap(JsonObject.of(root["response"]).map)
        if (!response.containsKey("clientDataJSON")) throw JsonException()
        response["clientDataJSON"] = b64url.encodeToString(clientData)
        root["response"] = response
        Json.encode(root)
    } catch (_: JsonException) {
        null
    }
}
