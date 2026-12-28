package com.vossken.credentials

/** What is known about a text field on a screen. */
internal data class FieldInfo(
    val hints: List<String> = emptyList(),
    val inputType: Int = 0,
    val htmlType: String? = null,
    val autocomplete: String? = null,
    /** The names and labels that people or developers gave the field. */
    val names: List<String> = emptyList(),
    val maxLength: Int? = null,
    val website: Website? = null,
    val focused: Boolean = false,
)

/** The positions of the fields to fill in, or null. */
internal data class LoginFields(val username: Int?, val password: Int?, val code: Int?) {
    val isEmpty get() = username == null && password == null && code == null

    companion object {
        private const val CLASS_MASK = 0x0f
        private const val VARIATION_MASK = 0xff0
        private const val TEXT = 1
        private const val NUMBER = 2
        private const val PHONE = 3
        private const val NUMBER_PASSWORD = 0x10
        private val TEXT_PASSWORDS = setOf(0x80, 0x90, 0xe0)
        private val TEXT_EMAILS = setOf(0x20, 0xd0)

        private val CODES = setOf("one-time-code", "smsotpcode", "2faappotpcode", "emailotpcode")
        private val PASSWORDS = setOf("password", "current-password")
        private val NEW_PASSWORDS = setOf("new-password", "newpassword")
        private val USERNAMES = setOf("username", "email", "emailaddress")
        private val NO_MARKS = setOf("", "on", "off")
        private val CODE_TYPES = setOf("text", "tel", "number")
        private const val CODE_LENGTH = 6
        private val CAMEL_CASE = Regex("(?<=[a-z])(?=[A-Z])")
        private val NO_WORD = Regex("[^\\p{L}\\p{N}]+")
        private val CODE_WORD =
            Regex("(?:code|token|input|field)*(?:totp|otp|mfa|2fa|tfa)(?:totp|otp|mfa|2fa|tfa|code|token|pin|input|field)*\\d*")
        private val CODE_PHRASE =
            Regex("\\b(?:two factor|2 factor|authenticator|authentication code|one time (?:code|password|passcode|pin))\\b")
        private val NOT_CODES =
            setOf("recovery", "backup", "phone", "mobile", "email", "mail", "username", "search", "name")
        private val PLAIN_TYPES = setOf("text", "email", "tel")

        private val FieldInfo.marks
            get() = (hints + listOfNotNull(autocomplete))
                .flatMap { it.lowercase().split(' ') }.toSet()

        private val FieldInfo.isText get() = inputType and CLASS_MASK == TEXT
        private val FieldInfo.variation get() = inputType and VARIATION_MASK

        private fun FieldInfo.has(marks: Set<String>) = this.marks.any { it in marks }

        private val FieldInfo.isCode get() = has(CODES) || isNamedCode

        /** Many websites don't mark the field for a code, but name it clearly. */
        private val FieldInfo.isNamedCode: Boolean
            get() {
                if (!marks.all { it in NO_MARKS }) return false
                if (htmlType != null && htmlType.lowercase() !in CODE_TYPES) return false
                val typed = inputType and CLASS_MASK
                if (typed != 0 && typed != TEXT && typed != NUMBER && typed != PHONE) return false
                if (isText && (variation in TEXT_PASSWORDS || variation in TEXT_EMAILS)) return false
                // Some websites have a field for each digit.
                if (maxLength != null && maxLength in 1 until CODE_LENGTH) return false
                val words = names.map { name ->
                    name.replace(CAMEL_CASE, " ").lowercase().split(NO_WORD).filter { it.isNotEmpty() }
                }
                if (words.any { name -> name.any { it in NOT_CODES } }) return false
                return words.any { name ->
                    name.any(CODE_WORD::matches) || CODE_PHRASE.containsMatchIn(name.joinToString(" "))
                }
            }

        private val FieldInfo.isAnyPassword
            get() = !isCode && (
                has(PASSWORDS) || has(NEW_PASSWORDS) || htmlType.equals("password", true) ||
                    (isText && variation in TEXT_PASSWORDS) ||
                    (inputType and CLASS_MASK == NUMBER && variation == NUMBER_PASSWORD)
                )

        private val FieldInfo.isPassword get() = isAnyPassword && !has(NEW_PASSWORDS)

        private val FieldInfo.isUsername
            get() = !isCode && !isAnyPassword && (
                has(USERNAMES) || htmlType.equals("email", true) ||
                    (isText && variation in TEXT_EMAILS)
                )

        private val FieldInfo.isPlain
            get() = !isCode && !isAnyPassword &&
                (htmlType == null || htmlType.lowercase() in PLAIN_TYPES) &&
                (inputType == 0 || isText)

        /**
         * Finds the login fields. Only fields of the same website as the focused
         * one count, because a page can hold parts of other websites.
         */
        fun find(fields: List<FieldInfo>): LoginFields {
            val website = websiteOf(fields)
            val own = fields.indices.filter { fields[it].website == website }
            val password = own.firstOrNull { fields[it].isPassword }
            return LoginFields(
                usernameOf(fields, own, password),
                password,
                own.firstOrNull { fields[it].isCode },
            )
        }

        /** Finds what a login that the user typed in consists of. A new password comes first. */
        fun findTyped(fields: List<FieldInfo>): LoginFields {
            val website = websiteOf(fields)
            val own = fields.indices.filter { fields[it].website == website }
            val password = own.firstOrNull { fields[it].isAnyPassword && fields[it].has(NEW_PASSWORDS) }
                ?: own.firstOrNull { fields[it].isPassword }
            return LoginFields(usernameOf(fields, own, password), password, null)
        }

        /** Without a mark, the username is the text field before the password. */
        private fun usernameOf(fields: List<FieldInfo>, own: List<Int>, password: Int?): Int? =
            own.firstOrNull { fields[it].isUsername }
                ?: password?.let { own.lastOrNull { i -> i < it && fields[i].isPlain } }

        fun websiteOf(fields: List<FieldInfo>): Website? {
            val asked = fields.firstOrNull { it.focused }
                ?: fields.firstOrNull { it.isAnyPassword || it.isCode || it.isUsername }
            return asked?.website
        }
    }
}
