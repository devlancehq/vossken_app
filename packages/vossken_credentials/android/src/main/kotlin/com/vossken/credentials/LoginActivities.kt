package com.vossken.credentials

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.service.autofill.Dataset
import android.view.View
import android.view.autofill.AutofillId
import android.view.autofill.AutofillManager
import android.view.autofill.AutofillValue
import androidx.annotation.RequiresApi
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPasswordOption
import androidx.credentials.PasswordCredential
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialUnknownException
import androidx.credentials.provider.PendingIntentHandler
import com.vossken.credentials.Results.Status

/** Lets the user choose a login for a website or an app. */
@RequiresApi(Build.VERSION_CODES.R)
internal abstract class LoginActivity : SheetActivity() {
    private lateinit var caller: Caller
    private lateinit var callerName: String
    private var wantsCode = false
    private var codeOnly = false

    /** Hands over the values. False if none of them fits. */
    protected abstract fun fill(login: Results.Login): Boolean

    protected fun choose(caller: Caller, wantsCode: Boolean, codeOnly: Boolean) {
        this.caller = caller
        this.wantsCode = wantsCode
        this.codeOnly = codeOnly
        callerName = when (caller) {
            is Caller.Web -> caller.host.orEmpty()
            is Caller.App -> appName(caller.packageName)
        }
        unlock(getString(R.string.vossken_unlock_to_fill, callerName), ::find)
    }

    private fun find() = step({ it.items(caller) }) { found ->
        if (found.status == Status.OK) showLogins(found.items) else fail()
    }

    private fun row(item: Results.Item): View {
        val reason = LoginList.reason(item, codeOnly)
        return views.row(
            views.circle(ItemTexts.letters(item.name), R.drawable.vossken_ic_label),
            item.name,
            if (reason == null) ItemTexts.line(item.username, ItemTexts.path(item.location))
            else getString(reason.text, reason.website),
            enabled = reason == null,
        ) { pick(item) }
    }

    private fun showLogins(items: List<Results.Item>) {
        val matching = items.filter { it.matches }
        val search = views.row(
            views.circle(null, R.drawable.vossken_ic_search),
            getString(R.string.vossken_fill_search),
            "",
        ) { showSearch(items) }
        val content = views.column(
            views.header(
                getString(R.string.vossken_fill_title),
                getString(R.string.vossken_choose_text, callerName),
            ),
        )
        if (items.isEmpty()) {
            content.addView(
                views.empty(
                    getString(R.string.vossken_fill_empty_title),
                    getString(R.string.vossken_fill_empty_text),
                ),
            )
        } else if (matching.isEmpty()) {
            content.addView(
                views.empty(
                    getString(R.string.vossken_fill_none_title, callerName),
                    getString(
                        if (caller is Caller.App) R.string.vossken_fill_none_text_app
                        else R.string.vossken_fill_none_text,
                    ),
                ),
            )
        }
        if (items.isNotEmpty()) {
            content.addView(views.group(matching.map(::row) + search, top = 24))
        }
        content.addView(views.note(R.drawable.vossken_ic_lock, R.string.vossken_fill_note))
        show(
            content,
            views.trailing(views.plain(getString(R.string.vossken_cancel), ::finishCancelled)),
        )
    }

    private fun showSearch(items: List<Results.Item>) {
        val found = views.column()
        fun render(query: String) {
            found.removeAllViews()
            val matches = ItemTexts.search(items, query)
            if (matches.isEmpty()) {
                found.addView(views.body(getString(R.string.vossken_search_none), top = 16))
                return
            }
            found.addView(views.group(matches.take(MAX_ROWS).map(::row), top = 16))
            if (matches.size > MAX_ROWS) {
                found.addView(views.body(getString(R.string.vossken_search_more), top = 12))
            }
        }
        val field = views.search(::render)
        render("")
        val content = views.column(
            views.header(
                getString(R.string.vossken_fill_search),
                getString(R.string.vossken_choose_text, callerName),
            ),
            field,
            found,
        )
        show(
            content,
            views.trailing(views.plain(getString(R.string.vossken_back)) { showLogins(items) }),
        )
        field.requestFocus()
    }

    private fun pick(item: Results.Item, anyway: Boolean = false, remember: Boolean = false) {
        showProgress(R.string.vossken_fill_title, null)
        step({ it.login(caller, item.id, wantsCode, anyway, remember) }) { login ->
            when (login.status) {
                Status.OK -> if (!fill(login)) {
                    showFailure(
                        getString(R.string.vossken_fill_nothing_title),
                        getString(R.string.vossken_fill_nothing_text),
                    )
                }
                Status.NOT_VERIFIED -> check(item, login)
                else -> fail()
            }
        }
    }

    /** Asks the item's website about the app. Only if that fails, asks the user. */
    private fun check(item: Results.Item, asked: Results.Login) {
        val app = caller as? Caller.App ?: return fail()
        val website = asked.website
        if (website.isEmpty()) return ask(item, app, asked)
        showProgress(R.string.vossken_fill_title, getString(R.string.vossken_checking_app))
        step({ it.isAppOf(website, app) }) { verified ->
            if (!verified) return@step ask(item, app, asked)
            step({ it.login(caller, item.id, wantsCode) }) { login ->
                if (login.status != Status.OK || !fill(login)) fail()
            }
        }
    }

    private fun ask(item: Results.Item, app: Caller.App, asked: Results.Login) {
        val remember = views.checkbox(R.string.vossken_fill_remember, checked = asked.isSavedHere)
        val fill = { pick(item, anyway = true, remember = remember.isChecked) }
        show(
            views.column(
                views.header(
                    getString(R.string.vossken_fill_app_title, callerName),
                    when {
                        asked.isUnconfirmed ->
                            getString(R.string.vossken_fill_app_text_saved, callerName, app.packageName)
                        asked.website.isEmpty() ->
                            getString(R.string.vossken_fill_app_text, callerName, app.packageName)
                        else -> getString(
                            R.string.vossken_fill_app_text_website,
                            asked.website,
                            callerName,
                            app.packageName,
                        )
                    },
                ),
                remember,
            ),
            views.trailing(
                views.plain(getString(R.string.vossken_cancel), ::finishCancelled),
                if (asked.isSavedHere) {
                    views.filled(getString(R.string.vossken_fill_action), onClick = fill)
                } else {
                    views.destructive(getString(R.string.vossken_fill_app_action), fill)
                },
            ),
        )
    }

    private companion object {
        const val MAX_ROWS = 50
    }
}

/** Fills in the login fields of a screen. */
@RequiresApi(Build.VERSION_CODES.R)
internal class LoginFillActivity : LoginActivity() {
    private lateinit var screen: LoginScreen

    override fun start() {
        screen = LoginScreen.readFrom(intent) ?: return fail()
        val caller = Callers.of(this, screen) ?: return fail()
        choose(
            caller,
            wantsCode = screen.code != null,
            codeOnly = screen.username == null && screen.password == null,
        )
    }

    // Older versions of Android don't have the newer builder.
    @Suppress("DEPRECATION")
    override fun fill(login: Results.Login): Boolean {
        val values = listOf(
            screen.username to login.username,
            screen.password to login.password,
            screen.code to login.code,
        ).mapNotNull { (id, value) -> id?.takeIf { value.isNotEmpty() }?.to(value) }
        if (values.isEmpty()) return false
        val dataset = Dataset.Builder(LoginAutofillService.row(this))
        values.forEach { (id: AutofillId, value) -> dataset.setValue(id, AutofillValue.forText(value)) }
        finishWith {
            setResult(
                Activity.RESULT_OK,
                Intent().putExtra(AutofillManager.EXTRA_AUTHENTICATION_RESULT, dataset.build()),
            )
        }
        return true
    }

    override fun answerCancelled() = setResult(Activity.RESULT_CANCELED)

    override fun answerFailed() = setResult(Activity.RESULT_CANCELED)
}

/** Gives a password to an app that asks the system for one. */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
internal class PasswordGetActivity : LoginActivity() {
    override fun start() {
        val provided = PendingIntentHandler.retrieveProviderGetCredentialRequest(intent)
        val caller = provided
            ?.takeIf { request -> request.credentialOptions.any { it is GetPasswordOption } }
            ?.let { Callers.of(this, it.callingAppInfo) }
            ?: return fail()
        choose(caller, wantsCode = false, codeOnly = false)
    }

    override fun fill(login: Results.Login): Boolean {
        if (login.password.isEmpty()) return false
        finishWith {
            val result = Intent()
            PendingIntentHandler.setGetCredentialResponse(
                result,
                GetCredentialResponse(PasswordCredential(login.username, login.password)),
            )
            setResult(Activity.RESULT_OK, result)
        }
        return true
    }

    override fun answerCancelled() = answer(GetCredentialCancellationException())

    override fun answerFailed() = answer(GetCredentialUnknownException())

    private fun answer(error: GetCredentialException) {
        val result = Intent()
        PendingIntentHandler.setGetCredentialException(result, error)
        setResult(Activity.RESULT_OK, result)
    }
}
