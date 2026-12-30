package com.vossken.credentials

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.view.View
import androidx.annotation.RequiresApi
import androidx.credentials.CreatePublicKeyCredentialRequest
import androidx.credentials.CreatePublicKeyCredentialResponse
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.CreateCredentialCancellationException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.CreateCredentialUnknownException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialUnknownException
import androidx.credentials.exceptions.NoCredentialException
import androidx.credentials.exceptions.domerrors.DomError
import androidx.credentials.exceptions.domerrors.InvalidStateError
import androidx.credentials.exceptions.domerrors.NotAllowedError
import androidx.credentials.exceptions.domerrors.NotSupportedError
import androidx.credentials.exceptions.publickeycredential.CreatePublicKeyCredentialDomException
import androidx.credentials.exceptions.publickeycredential.GetPublicKeyCredentialDomException
import androidx.credentials.provider.CallingAppInfo
import androidx.credentials.provider.PendingIntentHandler
import com.vossken.credentials.Results.Status

/** Client data for a caller that didn't bring its own hash. */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
private fun clientData(
    type: String,
    caller: Caller,
    info: CallingAppInfo,
    options: String,
): ByteArray? = when (caller) {
    is Caller.Web -> WebAuthnJson.clientData(type, options, caller.origin, null)
    is Caller.App -> Callers.currentCert(info.signingInfo)?.let {
        WebAuthnJson.clientData(type, options, Origins.apkKeyHash(it), caller.packageName)
    }
}

private fun website(rpId: String?, caller: Caller): String? =
    rpId?.lowercase()?.ifEmpty { null } ?: (caller as? Caller.Web)?.host

/** Signs in with a passkey. */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
internal class PasskeyGetActivity : SheetActivity() {
    private class Request(
        val caller: Caller,
        val options: String,
        val website: String,
        val clientDataHash: ByteArray,
        val clientData: ByteArray?,
    )

    private var failure: GetCredentialException = GetCredentialUnknownException()

    override fun start() {
        val provided = PendingIntentHandler.retrieveProviderGetCredentialRequest(intent)
        val option = provided?.credentialOptions
            ?.filterIsInstance<GetPublicKeyCredentialOption>()?.firstOrNull()
        val caller = provided?.let { Callers.of(this, it.callingAppInfo) }
        if (option == null || caller == null) return fail()
        val options = option.requestJson
        val website = website(WebAuthnJson.getRpId(options), caller) ?: return refuse()
        // Only a browser may bring the hash. An app could sign for another origin with it.
        val hash = option.clientDataHash?.takeIf { caller is Caller.Web }
        val clientData = if (hash != null) null else {
            clientData("webauthn.get", caller, provided.callingAppInfo, options) ?: return refuse()
        }
        val request =
            Request(caller, options, website, hash ?: WebAuthnJson.sha256(clientData!!), clientData)
        checkCaller(caller, website, R.string.vossken_unlock_title, { refuseApp(request) }) {
            unlock(getString(R.string.vossken_unlock_to_sign_in, website)) { find(request) }
        }
    }

    private fun find(request: Request) {
        step({ it.passkeys(request.caller, request.options) }) { found ->
            when (found.status) {
                Status.OK -> when (found.passkeys.size) {
                    0 -> showNone(request)
                    1 -> sign(request, found.passkeys.single())
                    else -> choose(request, found.passkeys)
                }
                Status.NOT_VERIFIED -> refuseApp(request)
                // Passkeys are never saved for a website that the core refuses.
                else -> showNone(request)
            }
        }
    }

    private fun showNone(request: Request) {
        failure = NoCredentialException()
        showFailure(
            getString(R.string.vossken_none_title, request.website),
            getString(R.string.vossken_none_text),
        )
    }

    private fun choose(request: Request, passkeys: List<Results.Passkey>) {
        val rows = passkeys.map { passkey ->
            val account = passkey.userName.ifEmpty { passkey.userDisplayName }
            views.row(
                views.circle(ItemTexts.letters(passkey.itemName), R.drawable.vossken_ic_label),
                account.ifEmpty { passkey.itemName },
                ItemTexts.line(
                    if (account.isEmpty()) "" else passkey.itemName,
                    ItemTexts.path(passkey.location),
                ),
            ) { sign(request, passkey) }
        }
        show(
            views.column(
                views.header(
                    getString(R.string.vossken_choose_title),
                    getString(R.string.vossken_choose_text, request.website),
                ),
                views.group(rows, top = 24),
            ),
            views.trailing(views.plain(getString(R.string.vossken_cancel), ::finishCancelled)),
        )
    }

    private fun sign(request: Request, passkey: Results.Passkey) {
        showProgress(R.string.vossken_unlock_title, null)
        step({ it.sign(request.caller, request.options, passkey, request.clientDataHash) }) { signed ->
            when (signed.status) {
                Status.OK -> {
                    val json = request.clientData
                        ?.let { WebAuthnJson.withClientData(signed.json, it) ?: return@step fail() }
                        ?: signed.json
                    finishWith {
                        val result = Intent()
                        PendingIntentHandler.setGetCredentialResponse(
                            result,
                            GetCredentialResponse(PublicKeyCredential(json)),
                        )
                        setResult(Activity.RESULT_OK, result)
                    }
                }
                Status.NO_CREDENTIAL -> showNone(request)
                else -> refuse()
            }
        }
    }

    private fun refuseApp(request: Request) {
        failure = GetPublicKeyCredentialDomException(NotAllowedError())
        showAppRefused(request.caller, request.website)
    }

    private fun refuse() {
        failure = GetPublicKeyCredentialDomException(NotAllowedError())
        fail()
    }

    override fun answerCancelled() = answer(GetCredentialCancellationException())

    override fun answerFailed() = answer(failure)

    private fun answer(error: GetCredentialException) {
        val result = Intent()
        PendingIntentHandler.setGetCredentialException(result, error)
        setResult(Activity.RESULT_OK, result)
    }
}

/** Saves a new passkey. */
@RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
internal class PasskeyCreateActivity : SheetActivity() {
    private class Request(
        val caller: Caller,
        val options: String,
        val website: String,
        val clientData: ByteArray?,
    )

    private var failure: CreateCredentialException = CreateCredentialUnknownException()

    override fun start() {
        val provided = PendingIntentHandler.retrieveProviderCreateCredentialRequest(intent)
        val asked = provided?.callingRequest as? CreatePublicKeyCredentialRequest
        val caller = provided?.let { Callers.of(this, it.callingAppInfo) }
        if (asked == null || caller == null) return fail()
        val options = asked.requestJson
        val website = website(WebAuthnJson.createRpId(options), caller) ?: return refuse()
        // Only a browser puts its own client data into the answer.
        val clientData = if (asked.clientDataHash != null && caller is Caller.Web) null else {
            clientData("webauthn.create", caller, provided.callingAppInfo, options)
                ?: return refuse()
        }
        val request = Request(caller, options, website, clientData)
        checkCaller(caller, website, R.string.vossken_save_title, { refuseApp(request) }) {
            unlock(getString(R.string.vossken_unlock_to_save, website)) { find(request) }
        }
    }

    private fun find(request: Request) {
        step({ it.items(request.caller) }) { found ->
            if (found.status == Status.OK) TargetForm(request, found.items).show() else refuseWebsite()
        }
    }

    private inner class TargetForm(private val request: Request, items: List<Results.Item>) {
        private val suggested = items.filter { it.matches }
        private val others = items.filterNot { it.matches }
        private val newItem = Target.NewItem(request.website)
        private var selected: Target = suggested.firstOrNull()?.target ?: newItem
        private var query: String? = null

        private val main = views.column()
        private val search = views.column()
        private val found = views.column()

        private val Results.Item.target get() = Target.Item(id, rev)

        fun show() {
            render()
            show(
                views.column(
                    views.header(
                        getString(R.string.vossken_save_title),
                        ItemTexts.line(
                            WebAuthnJson.createUserName(request.options),
                            request.website,
                        ),
                    ),
                    views.label(R.string.vossken_save_to),
                    main,
                    search,
                    found,
                    views.note(R.drawable.vossken_ic_lock, R.string.vossken_save_note),
                ),
                views.trailing(
                    views.plain(getString(R.string.vossken_cancel), ::finishCancelled),
                    views.filled(getString(R.string.vossken_save_action)) {
                        save(request, selected, replace = false)
                    },
                ),
            )
        }

        private fun select(target: Target) {
            selected = target
            render()
        }

        private fun itemRow(item: Results.Item, prefix: String): View = views.row(
            views.circle(ItemTexts.letters(item.name), R.drawable.vossken_ic_label),
            item.name,
            ItemTexts.line(prefix, item.username, ItemTexts.path(item.location)),
            selected = selected == item.target,
        ) { select(item.target) }

        private fun render() {
            val rows = suggested.map { itemRow(it, getString(R.string.vossken_save_suggested)) } +
                views.row(
                    views.circle(null, R.drawable.vossken_ic_post_add),
                    getString(R.string.vossken_save_new_item),
                    getString(R.string.vossken_save_new_item_text, request.website),
                    selected = selected == newItem,
                ) { select(newItem) }
            val more = if (query != null || others.isEmpty()) emptyList() else listOf(
                views.row(
                    views.circle(null, R.drawable.vossken_ic_search),
                    getString(R.string.vossken_save_other_item),
                    "",
                    onClick = ::openSearch,
                ),
            )
            main.removeAllViews()
            main.addView(views.group(rows + more))
            renderFound()
        }

        private fun openSearch() {
            query = ""
            val field = views.search {
                query = it
                renderFound()
            }
            search.addView(field)
            render()
            field.requestFocus()
        }

        private fun renderFound() {
            found.removeAllViews()
            val matches = ItemTexts.search(others, query ?: return)
            if (matches.isEmpty()) {
                found.addView(views.body(getString(R.string.vossken_search_none), top = 16))
                return
            }
            found.addView(views.group(matches.take(MAX_ROWS).map { itemRow(it, "") }))
            if (matches.size > MAX_ROWS) {
                found.addView(views.body(getString(R.string.vossken_search_more), top = 12))
            }
        }
    }

    private fun save(request: Request, target: Target, replace: Boolean) {
        showProgress(R.string.vossken_save_title, null)
        step({ it.createPasskey(request.caller, request.options, target, replace) }) { saved ->
            when (saved.status) {
                Status.OK -> {
                    val json = request.clientData
                        ?.let { WebAuthnJson.withClientData(saved.json, it) ?: return@step fail() }
                        ?: saved.json
                    finishWith {
                        val result = Intent()
                        PendingIntentHandler.setCreateCredentialResponse(
                            result,
                            CreatePublicKeyCredentialResponse(json),
                        )
                        setResult(Activity.RESULT_OK, result)
                    }
                }
                Status.EXISTS -> confirmReplace(request, target, saved.losesData)
                Status.EXCLUDED -> {
                    failWith(InvalidStateError())
                    showFailure(
                        getString(R.string.vossken_excluded_title),
                        getString(R.string.vossken_excluded_text, request.website),
                    )
                }
                Status.NOT_SUPPORTED -> {
                    failWith(NotSupportedError())
                    showFailure(
                        getString(R.string.vossken_not_supported_title),
                        getString(R.string.vossken_not_supported_text, request.website),
                    )
                }
                Status.NOT_VERIFIED -> refuseApp(request)
                else -> refuseWebsite()
            }
        }
    }

    private fun confirmReplace(request: Request, target: Target, losesData: Boolean) = show(
        views.header(
            getString(R.string.vossken_replace_title),
            listOfNotNull(
                getString(R.string.vossken_replace_text, request.website),
                if (losesData) getString(R.string.vossken_replace_data, request.website) else null,
            ).joinToString("\n\n"),
        ),
        views.trailing(
            views.plain(getString(R.string.vossken_back)) { find(request) },
            views.destructive(getString(R.string.vossken_replace_action)) {
                save(request, target, replace = true)
            },
        ),
    )

    private fun failWith(error: DomError) {
        failure = CreatePublicKeyCredentialDomException(error)
    }

    private fun refuseApp(request: Request) {
        failWith(NotAllowedError())
        showAppRefused(request.caller, request.website)
    }

    private fun refuseWebsite() {
        failWith(NotAllowedError())
        showFailure(
            getString(R.string.vossken_not_supported_title),
            getString(R.string.vossken_website_refused_text),
        )
    }

    private fun refuse() {
        failWith(NotAllowedError())
        fail()
    }

    override fun answerCancelled() = answer(CreateCredentialCancellationException())

    override fun answerFailed() = answer(failure)

    private fun answer(error: CreateCredentialException) {
        val result = Intent()
        PendingIntentHandler.setCreateCredentialException(result, error)
        setResult(Activity.RESULT_OK, result)
    }

    private companion object {
        const val MAX_ROWS = 50
    }
}
