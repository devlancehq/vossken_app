package com.vossken.credentials

import androidx.credentials.providerevents.exception.ImportCredentialsCancellationException
import androidx.credentials.providerevents.exception.ImportCredentialsNoExportOptionException
import androidx.credentials.providerevents.exception.ImportCredentialsSystemErrorException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class CredentialReceiverTest {
    @Test
    fun cancellingIsNotAnError() {
        assertNull(CredentialReceiver.errorCode(ImportCredentialsCancellationException()))
    }

    @Test
    fun tellsWhenNoAppCanSend() {
        assertEquals(
            "noSender",
            CredentialReceiver.errorCode(ImportCredentialsNoExportOptionException()),
        )
    }

    @Test
    fun otherErrorsHaveNoDetails() {
        assertEquals(
            "unavailable",
            CredentialReceiver.errorCode(ImportCredentialsSystemErrorException("secret")),
        )
        assertEquals("unavailable", CredentialReceiver.errorCode(IllegalStateException("secret")))
    }
}
