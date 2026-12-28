package com.vossken.credentials

import android.app.assist.AssistStructure
import android.content.Intent
import android.os.Build
import android.view.View
import android.view.autofill.AutofillId
import androidx.annotation.RequiresApi
import androidx.core.content.IntentCompat

/** The login fields of a screen, and the app and website it belongs to. */
@RequiresApi(Build.VERSION_CODES.R)
internal class LoginScreen(
    val packageName: String,
    val website: Website?,
    val username: AutofillId?,
    val password: AutofillId?,
    val code: AutofillId?,
    val typedUsername: AutofillId? = null,
    val typedPassword: AutofillId? = null,
) {
    val ids: List<AutofillId> get() = listOfNotNull(username, password, code)

    fun writeTo(intent: Intent): Intent = intent
        .putExtra(PACKAGE, packageName)
        .putExtra(HOST, website?.host)
        .putExtra(SCHEME, website?.scheme)
        .putExtra(USERNAME, username)
        .putExtra(PASSWORD, password)
        .putExtra(CODE, code)

    companion object {
        private const val PACKAGE = "package"
        private const val HOST = "host"
        private const val SCHEME = "scheme"
        private const val USERNAME = "username"
        private const val PASSWORD = "password"
        private const val CODE = "code"
        private const val MAX_FIELDS = 200

        fun readFrom(intent: Intent): LoginScreen? {
            fun id(name: String) =
                IntentCompat.getParcelableExtra(intent, name, AutofillId::class.java)
            return LoginScreen(
                intent.getStringExtra(PACKAGE) ?: return null,
                intent.getStringExtra(HOST)?.let { Website(it, intent.getStringExtra(SCHEME)) },
                id(USERNAME),
                id(PASSWORD),
                id(CODE),
            )
        }

        /** Null if the screen has no login fields. */
        fun parse(structure: AssistStructure): LoginScreen? {
            val (app, fields, ids) = read(structure) ?: return null
            val found = LoginFields.find(fields)
            val typed = LoginFields.findTyped(fields)
            if (found.isEmpty && typed.isEmpty) return null
            return LoginScreen(
                app,
                LoginFields.websiteOf(fields),
                found.username?.let(ids::get),
                found.password?.let(ids::get),
                found.code?.let(ids::get),
                typed.username?.let(ids::get),
                typed.password?.let(ids::get),
            )
        }

        /** The login that the user typed in on one or more [screens], the last one last. */
        fun typed(screens: List<AssistStructure>): TypedLogin? = TypedLogin.of(
            screens.mapNotNull { structure ->
                val (app, fields, _, values) = read(structure) ?: return@mapNotNull null
                val typed = LoginFields.findTyped(fields)
                TypedLogin(
                    app,
                    LoginFields.websiteOf(fields),
                    typed.username?.let(values::get).orEmpty(),
                    typed.password?.let(values::get).orEmpty(),
                )
            },
        )

        private data class Fields(
            val app: String,
            val fields: List<FieldInfo>,
            val ids: List<AutofillId>,
            val values: List<String>,
        )

        private fun read(structure: AssistStructure): Fields? {
            val fields = mutableListOf<FieldInfo>()
            val ids = mutableListOf<AutofillId>()
            val values = mutableListOf<String>()

            fun visit(node: AssistStructure.ViewNode, inherited: Website?) {
                if (node.visibility != View.VISIBLE) return
                val website = node.webDomain?.ifEmpty { null }
                    ?.let { Website(it.lowercase(), node.webScheme) } ?: inherited
                val id = node.autofillId
                val important = node.importantForAutofill
                if (id != null && node.autofillType == View.AUTOFILL_TYPE_TEXT &&
                    important != View.IMPORTANT_FOR_AUTOFILL_NO &&
                    important != View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS &&
                    fields.size < MAX_FIELDS
                ) {
                    val html = node.htmlInfo
                    fun attribute(name: String) =
                        html?.attributes?.firstOrNull { it.first.equals(name, true) }?.second
                    fields += FieldInfo(
                        hints = node.autofillHints?.toList().orEmpty(),
                        inputType = node.inputType,
                        htmlType = attribute("type"),
                        autocomplete = attribute("autocomplete"),
                        names = listOfNotNull(
                            attribute("name"),
                            attribute("id"),
                            attribute("label"),
                            node.idEntry,
                            node.hint,
                        ),
                        maxLength = attribute("maxlength")?.toIntOrNull(),
                        website = website,
                        focused = node.isFocused,
                    )
                    ids += id
                    values += node.autofillValue?.takeIf { it.isText }?.textValue?.toString().orEmpty()
                }
                if (important == View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS) return
                for (i in 0 until node.childCount) visit(node.getChildAt(i), website)
            }

            for (i in 0 until structure.windowNodeCount) {
                visit(structure.getWindowNodeAt(i).rootViewNode, null)
            }
            // The system makes sure that this is the app that asks.
            val app = structure.activityComponent?.packageName ?: return null
            return Fields(app, fields, ids, values)
        }
    }
}
