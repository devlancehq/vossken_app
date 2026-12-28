package com.vossken.credentials

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.inputmethod.EditorInfo
import android.widget.Toast
import androidx.annotation.RequiresApi
import androidx.annotation.StringRes
import androidx.core.widget.doAfterTextChanged
import androidx.credentials.CreatePasswordRequest
import androidx.credentials.CreatePasswordResponse
import androidx.credentials.exceptions.CreateCredentialCancellationException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.CreateCredentialUnknownException
import androidx.credentials.provider.PendingIntentHandler
import com.vossken.credentials.Results.Status

/** Saves a login that the user typed in, or updates its password. */
@RequiresApi(Build.VERSION_CODES.R)
internal abstract class SaveActivity : SheetActivity() {
    private lateinit var caller: Caller
    private lateinit var callerName: String
    private var password = ""

    /** The username that the vault was searched for. */
    private var username = ""

    /** Tells the system that the login is in the vault. */
    protected abstract fun answerSaved()

    protected fun save(caller: Caller, username: String, password: String) {
        if (password.isEmpty()) return fail()
        this.caller = caller
        this.password = password
        callerName = when (caller) {
            is Caller.Web -> caller.host.orEmpty()
            is Caller.App -> appName(caller.packageName)
        }
        unlock(getString(R.string.vossken_unlock_to_save_login, callerName)) {
            find(username.trim(), ::showNew)
        }
    }

    private fun find(username: String, ifNew: () -> Unit) {
        this.username = username
        step({ it.saveMatches(caller, username, password) }) { found ->
            when (found.status) {
                Status.NEW -> ifNew()
                Status.UPDATE -> showUpdate(found.items, found.replaces)
                Status.EXISTS -> showExists(found.items.first())
                else -> fail()
            }
        }
    }

    private fun showNew() = showNew(callerName)

    private fun showNew(itemName: String) {
        val name = views.field(
            R.string.vossken_login_name,
            R.drawable.vossken_ic_label,
            secret = false,
            action = EditorInfo.IME_ACTION_NEXT,
        )
        val account = views.field(
            R.string.vossken_login_username,
            R.drawable.vossken_ic_person,
            secret = false,
            action = EditorInfo.IME_ACTION_DONE,
        ).apply { layoutParams = views.wide(12) }
        name.editText!!.setText(itemName)
        name.editText!!.doAfterTextChanged { name.error = null }
        account.editText!!.setText(username)
        val app = caller as? Caller.App
        show(
            views.column(
                views.header(
                    getString(R.string.vossken_login_save_title),
                    getString(R.string.vossken_login_save_text, callerName),
                ),
                name,
                account,
                views.group(
                    listOf(
                        if (app == null) {
                            views.value(
                                R.drawable.vossken_ic_link,
                                R.string.vossken_login_website,
                                callerName,
                            )
                        } else {
                            views.value(
                                R.drawable.vossken_ic_phone,
                                R.string.vossken_login_app,
                                app.packageName,
                            )
                        },
                        views.value(
                            R.drawable.vossken_ic_password,
                            R.string.vossken_login_password,
                            HIDDEN,
                            spoken = getString(R.string.vossken_login_hidden),
                        ),
                    ),
                    top = 16,
                ),
                views.note(
                    R.drawable.vossken_ic_lock,
                    if (app == null) R.string.vossken_login_note
                    else R.string.vossken_login_note_app,
                ),
            ),
            views.trailing(
                views.plain(getString(R.string.vossken_cancel), ::finishCancelled),
                views.filled(getString(R.string.vossken_save_action)) {
                    val chosen = name.editText!!.text.toString().trim()
                    if (chosen.isEmpty()) {
                        name.error = getString(R.string.vossken_login_name_missing)
                        name.requestFocus()
                    } else {
                        saveNew(chosen, account.editText!!.text.toString().trim())
                    }
                },
            ),
        )
    }

    private fun saveNew(name: String, account: String) {
        val store = { store(Target.NewItem(name), R.string.vossken_login_saved) }
        showProgress(R.string.vossken_login_save_title, null)
        // Another username can belong to a login that is saved already.
        if (account == username) store() else find(account, store)
    }

    private fun showUpdate(items: List<Results.Item>, replaces: Boolean, chosen: Results.Item? = null) {
        val item = chosen ?: items.singleOrNull()
        val rows = items.map {
            views.row(
                views.circle(ItemTexts.letters(it.name), R.drawable.vossken_ic_label),
                it.name,
                ItemTexts.line(it.username, ItemTexts.path(it.location)),
                selected = if (items.size > 1) it == item else null,
                onClick = if (items.size > 1) ({ showUpdate(items, replaces, it) }) else null,
            )
        }
        val update = views.filled(getString(R.string.vossken_login_update_action)) {
            if (item != null) {
                showProgress(R.string.vossken_login_update_running, null)
                store(Target.Item(item.id, item.rev), R.string.vossken_login_updated)
            }
        }
        update.isEnabled = item != null
        show(
            views.column(
                views.header(
                    if (items.size == 1) {
                        getString(R.string.vossken_login_update_title, items.single().name)
                    } else {
                        getString(R.string.vossken_login_update_title_many)
                    },
                    getString(
                        if (replaces) R.string.vossken_login_update_text
                        else R.string.vossken_login_update_text_none,
                        username,
                        callerName,
                    ),
                ),
                views.group(rows, top = 24),
                views.note(
                    R.drawable.vossken_ic_lock,
                    if (replaces) R.string.vossken_login_update_note
                    else R.string.vossken_login_update_note_none,
                ),
            ),
            views.stacked(
                update,
                views.outlined(getString(R.string.vossken_login_save_new), onClick = ::showNew),
            ),
        )
    }

    private fun showExists(item: Results.Item) = show(
        views.header(
            getString(R.string.vossken_login_exists_title),
            getString(R.string.vossken_login_exists_text, item.name),
        ),
        views.trailing(
            views.filled(getString(R.string.vossken_close)) { finishWith(::answerSaved) },
        ),
    )

    private fun store(target: Target, @StringRes message: Int) =
        step({ it.save(caller, username, password, target) }) { status ->
            if (status != Status.OK) return@step fail()
            finishWith {
                answerSaved()
                Toast.makeText(applicationContext, message, Toast.LENGTH_SHORT).show()
            }
        }

    private companion object {
        const val HIDDEN = "••••••••••••"
    }
}

/** Saves what was typed into the login fields of a screen. */
@RequiresApi(Build.VERSION_CODES.R)
internal class LoginSaveActivity : SaveActivity() {
    override fun start() {
        val login = TypedLogins.take(intent.getStringExtra(TOKEN), SystemClock.elapsedRealtime())
        val caller = login?.let { Callers.of(this, it) } ?: return fail()
        save(caller, login.username, login.password)
    }

    override fun answerSaved() = setResult(Activity.RESULT_OK)

    override fun answerCancelled() = setResult(Activity.RESULT_CANCELED)

    override fun answerFailed() = setResult(Activity.RESULT_CANCELED)

    companion object {
        const val TOKEN = "token"
    }
}

/** Saves a password that an app hands to the system. */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
internal class PasswordCreateActivity : SaveActivity() {
    override fun start() {
        val provided = PendingIntentHandler.retrieveProviderCreateCredentialRequest(intent)
        val asked = provided?.callingRequest as? CreatePasswordRequest
        val caller = provided?.let { Callers.of(this, it.callingAppInfo) }
        if (asked == null || caller == null) return fail()
        save(caller, asked.id, asked.password)
    }

    override fun answerSaved() {
        val result = Intent()
        PendingIntentHandler.setCreateCredentialResponse(result, CreatePasswordResponse())
        setResult(Activity.RESULT_OK, result)
    }

    override fun answerCancelled() = answer(CreateCredentialCancellationException())

    override fun answerFailed() = answer(CreateCredentialUnknownException())

    private fun answer(error: CreateCredentialException) {
        val result = Intent()
        PendingIntentHandler.setCreateCredentialException(result, error)
        setResult(Activity.RESULT_OK, result)
    }
}
