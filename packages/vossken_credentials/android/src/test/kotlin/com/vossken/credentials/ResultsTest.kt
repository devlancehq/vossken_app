package com.vossken.credentials

import com.vossken.credentials.Results.Status
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class ResultsTest {
    private fun json(text: String) = Json.parse(text)

    @Test
    fun `reads items`() {
        val result = Results.items(
            json(
                """{"status":"ok","site":"github.com","items":[
                {"itemId":"a","rev":"1","name":"GitHub","username":"me","location":[],"matches":true,"website":"github.com","hasTotp":true},
                {"itemId":"b","rev":"2","name":"Bank","location":["Money"],"matches":false,"website":"","hasTotp":false,"reason":"otherSite"}]}""",
            ),
        )
        assertEquals(Status.OK, result.status)
        assertEquals(Results.Item("a", "1", "GitHub", "me", emptyList(), true, "github.com", true), result.items[0])
        assertEquals(listOf("Money"), result.items[1].location)
        assertEquals("otherSite", result.items[1].reason)
    }

    @Test
    fun `reads what saving would do`() {
        val new = Results.saveMatches(json("""{"status":"new","items":[]}"""))
        assertEquals(Results.Status.NEW, new.status)
        val update = Results.saveMatches(json("""{"status":"update","replaces":true,"items":[]}"""))
        assertEquals(Results.Status.UPDATE to true, update.status to update.replaces)
        assertEquals(Results.Status.OK, Results.saved(json("""{"status":"ok","itemId":"a"}""")))
    }

    @Test
    fun `reads the values to fill in`() {
        val login = Results.login(json("""{"status":"ok","username":"me","password":"p","totp":"123456"}"""))
        assertEquals(listOf("me", "p", "123456", ""), login.run { listOf(username, password, code, website) })
        assertEquals(false, login.isUnconfirmed || login.isSavedHere)
        val linked = Results.login(json("""{"status":"notVerified","app":"pending","savedHere":true}"""))
        assertEquals(true, linked.isUnconfirmed && linked.isSavedHere)
        val asks = Results.login(json("""{"status":"notVerified","domain":"github.com"}"""))
        assertEquals(Status.NOT_VERIFIED to "github.com", asks.status to asks.website)
        assertEquals("", asks.password)
    }

    @Test
    fun `reads passkeys`() {
        val result = Results.passkeys(
            json(
                """{"status":"ok","rpId":"github.com","passkeys":[{"itemId":"a","fieldId":"f",
                "itemName":"GitHub","userName":"me","userDisplayName":"Me","location":["Work"]}]}""",
            ),
        )
        assertEquals(
            listOf(Results.Passkey("a", "f", "GitHub", "me", "Me", listOf("Work"))),
            result.passkeys,
        )
    }

    @Test
    fun `only ok has an answer, and an unknown status is refused`() {
        assertEquals("{}", Results.response(json("""{"status":"ok","responseJson":"{}"}""")).json)
        assertEquals(Status.EXISTS, Results.response(json("""{"status":"exists"}""")).status)
        assertEquals(Status.REFUSED, Results.response(json("""{"status":"something"}""")).status)
        assertEquals(Status.REFUSED, Results.response(json("""{"status":""}""")).status)
    }

    @Test
    fun `says when replacing a passkey can lose data`() {
        assertEquals(false, Results.response(json("""{"status":"exists"}""")).losesData)
        assertEquals(true, Results.response(json("""{"status":"exists","hasPrf":true}""")).losesData)
    }

    @Test
    fun `missing and wrong values are failures`() {
        assertFailsWith<CoreFailure> { Results.items(json("""{"status":"ok"}""")) }
        assertFailsWith<CoreFailure> { Results.response(json("""{"status":"ok"}""")) }
        assertFailsWith<CoreFailure> { Results.handle(json("""{"handle":0}""")) }
        assertFailsWith<CoreFailure> { Results.verified(json("""{"verified":"true"}""")) }
        assertFailsWith<CoreFailure> { Results.biometricGate(json("""{"gate":"open"}""")) }
        assertFailsWith<CoreFailure> { Results.vaultStatus(null) }
    }

    @Test
    fun `the biometric binding is the one of the app`() {
        val status = Results.vaultStatus(json("""{"locked":true,"vaultId":"V","deviceId":"D"}"""))
        assertEquals("vault:V|bio-unlock|D|v1", status.binding)
    }
}
