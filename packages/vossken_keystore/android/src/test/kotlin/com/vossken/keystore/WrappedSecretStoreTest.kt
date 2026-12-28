package com.vossken.keystore

import java.io.File
import java.nio.file.Files
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** File format + fail-closed rules, with a software AES key instead of Android Keystore. */
class WrappedSecretStoreTest {
    private lateinit var dir: File
    private var key: SecretKey? = null
    private lateinit var store: WrappedSecretStore

    private fun newKey(): SecretKey = KeyGenerator.getInstance("AES").apply { init(256) }.generateKey()

    // Not a real Secret Key.
    private fun value() = "V1-TEST-TEST-TEST".toByteArray()

    @BeforeTest
    fun setUp() {
        dir = Files.createTempDirectory("vossken-keystore").toFile()
        key = null
        store = WrappedSecretStore(File(dir, "ks")) { create ->
            if (key == null && create) key = newKey()
            key
        }
    }

    @AfterTest
    fun tearDown() {
        dir.deleteRecursively()
    }

    private fun file() = File(dir, "ks/vault.bin")

    @Test
    fun roundTripAndInputIsZeroed() {
        val input = value()
        store.save("vault", input)
        assertTrue(input.all { it == 0.toByte() }, "save consumes its input")
        assertContentEquals(value(), store.read("vault"))
    }

    @Test
    fun nothingStoredIsNull() {
        assertNull(store.read("vault"))
    }

    @Test
    fun fileHoldsNoPlaintextAndHasTheFormat() {
        store.save("vault", value())
        val bytes = file().readBytes()
        assertEquals(WrappedSecretStore.VERSION, bytes[0])
        assertEquals(1 + 12 + value().size + 16, bytes.size)
        assertFalse(String(bytes, Charsets.ISO_8859_1).contains("V1-TEST"))
    }

    @Test
    fun replaceKeepsOnlyTheNewValue() {
        store.save("vault", value())
        store.save("vault", "V1-OTHER".toByteArray())
        assertContentEquals("V1-OTHER".toByteArray(), store.read("vault"))
        assertEquals(listOf("vault.bin"), File(dir, "ks").list()!!.toList())
    }

    @Test
    fun tamperedFileIsKeyUnusable() {
        store.save("vault", value())
        val bytes = file().readBytes()
        bytes[bytes.size - 1] = (bytes[bytes.size - 1].toInt() xor 1).toByte()
        file().writeBytes(bytes)
        assertEquals(KeystoreError.keyUnusable, assertFailsWith<KeystoreFailure> { store.read("vault") }.error)
    }

    @Test
    fun fileMovedToAnotherAccountIsKeyUnusable() {
        store.save("vault", value())
        file().renameTo(File(dir, "ks/other.bin"))
        assertEquals(KeystoreError.keyUnusable, assertFailsWith<KeystoreFailure> { store.read("other") }.error)
    }

    @Test
    fun wrappingKeyGoneIsKeyUnusableNeverNull() {
        store.save("vault", value())
        key = null
        assertEquals(KeystoreError.keyUnusable, assertFailsWith<KeystoreFailure> { store.read("vault") }.error)
    }

    @Test
    fun otherKeyIsKeyUnusable() {
        store.save("vault", value())
        key = newKey()
        assertEquals(KeystoreError.keyUnusable, assertFailsWith<KeystoreFailure> { store.read("vault") }.error)
    }

    @Test
    fun badShapeIsCorrupted() {
        file().parentFile.mkdirs()
        file().writeBytes(byteArrayOf(9, 1, 2, 3))
        assertEquals(KeystoreError.corrupted, assertFailsWith<KeystoreFailure> { store.read("vault") }.error)
    }

    @Test
    fun keyUnusableThenSavingAgainRecovers() {
        store.save("vault", value())
        key = null // e.g. Keystore entry lost after a device restore
        assertEquals(KeystoreError.keyUnusable, assertFailsWith<KeystoreFailure> { store.read("vault") }.error)
        store.save("vault", value()) // the user typed it; a new wrapping key is made
        assertContentEquals(value(), store.read("vault"))
    }

    @Test
    fun badAccountsAndSizesAreRefused() {
        for (account in listOf("", "../x", "Vault", "a/b", "a".repeat(65))) {
            assertFailsWith<KeystoreFailure> { store.save(account, value()) }
            assertFailsWith<KeystoreFailure> { store.read(account) }
        }
        assertFailsWith<KeystoreFailure> { store.save("vault", ByteArray(0)) }
        assertFailsWith<KeystoreFailure> { store.save("vault", ByteArray(257)) }
    }

    @Test
    fun noKeyAvailableOnSaveIsUnavailable() {
        val noKey = WrappedSecretStore(File(dir, "ks")) { null }
        assertEquals(KeystoreError.unavailable, assertFailsWith<KeystoreFailure> { noKey.save("vault", value()) }.error)
    }

    @Test
    fun deleteReportsWhetherAccountsAreLeft() {
        store.save("vault", value())
        store.save("other", value())
        assertTrue(store.delete("vault"))
        assertNull(store.read("vault"))
        assertFalse(store.delete("other"))
        assertFalse(store.delete("other"), "deleting nothing is fine")
    }
}
