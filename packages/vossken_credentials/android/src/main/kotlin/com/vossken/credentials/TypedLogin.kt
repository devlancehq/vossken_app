package com.vossken.credentials

import java.util.UUID

/** A login that the user typed into an app or website, to be saved. */
internal class TypedLogin(
    val packageName: String,
    val website: Website?,
    val username: String,
    val password: String,
) {
    companion object {
        /**
         * Joins the steps of a sign-in. The username can come from an earlier
         * step, but only of the same app and website. Null without a password.
         */
        fun of(steps: List<TypedLogin>): TypedLogin? {
            val last = steps.lastOrNull { it.password.isNotEmpty() } ?: return null
            val username = steps.subList(0, steps.indexOf(last) + 1).lastOrNull {
                it.username.isNotEmpty() && it.packageName == last.packageName &&
                    it.website == last.website
            }?.username.orEmpty()
            return TypedLogin(last.packageName, last.website, username, last.password)
        }
    }
}

/**
 * Hands a typed login to its sheet. It stays in this process's memory, because
 * an intent would leave the process. Only the latest one is kept, for a while.
 */
internal object TypedLogins {
    private const val KEPT_FOR_MS = 5 * 60 * 1000L

    private var kept: Triple<String, Long, TypedLogin>? = null

    @Synchronized
    fun put(login: TypedLogin, now: Long): String {
        val token = UUID.randomUUID().toString()
        kept = Triple(token, now, login)
        return token
    }

    /** Null if it was taken before, or is too old. */
    @Synchronized
    fun take(token: String?, now: Long): TypedLogin? {
        val (known, since, login) = kept ?: return null
        if (known != token) return null
        kept = null
        return login.takeIf { now - since in 0..KEPT_FOR_MS }
    }
}
