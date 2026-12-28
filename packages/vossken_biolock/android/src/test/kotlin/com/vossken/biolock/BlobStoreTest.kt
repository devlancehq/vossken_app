package com.vossken.biolock

import java.io.File
import java.nio.file.Files
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** The blob format with a software AES key (the real key is biometric-bound in Keystore). */
class BlobStoreTest {
    private lateinit var dir: File
    private lateinit var store: BlobStore
    private lateinit var key: SecretKey
    private val binding = "vault:v1|bio-unlock|d1|v1"

    @BeforeTest
    fun setUp() {
        dir = Files.createTempDirectory("biolock").toFile()
        store = BlobStore(File(dir, "vossken-biolock"))
        key = KeyGenerator.getInstance("AES").apply { init(256) }.generateKey()
    }

    @AfterTest
    fun tearDown() {
        dir.deleteRecursively()
    }

    private fun encrypt() = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key) }

    private fun decrypt(iv: ByteArray) = Cipher.getInstance("AES/GCM/NoPadding").apply {
        init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(BlobStore.TAG_BITS, iv))
    }

    private fun secret() = ByteArray(32) { (it + 1).toByte() }

    private fun openWith(binding: String, account: String = "vault"): ByteArray {
        val sealed = store.read(account)
        return store.open(decrypt(sealed.iv), account, binding, sealed)
    }

    @Test
    fun roundTripZeroesTheSecret() {
        val s = secret()
        store.seal(encrypt(), "vault", binding, s)
        assertTrue(s.all { it == 0.toByte() })
        assertTrue(store.exists("vault"))
        assertContentEquals(secret(), openWith(binding))
        val raw = File(dir, "vossken-biolock/vault.bin").readBytes()
        assertEquals(1 + 12 + 32 + 16, raw.size)
        assertEquals(BlobStore.VERSION, raw[0])
    }

    @Test
    fun anotherBindingNeverOpens() {
        store.seal(encrypt(), "vault", binding, secret())
        val e = assertFailsWith<BiolockFailure> { openWith("vault:v2|bio-unlock|d1|v1") }
        assertEquals(BiolockError.tampered, e.error)
    }

    @Test
    fun aBlobMovedToAnotherAccountNeverOpens() {
        store.seal(encrypt(), "vault", binding, secret())
        File(dir, "vossken-biolock/vault.bin").renameTo(File(dir, "vossken-biolock/other.bin"))
        assertEquals(BiolockError.tampered, assertFailsWith<BiolockFailure> { openWith(binding, "other") }.error)
    }

    @Test
    fun aFlippedByteOrWrongShapeIsTampered() {
        store.seal(encrypt(), "vault", binding, secret())
        val f = File(dir, "vossken-biolock/vault.bin")
        val raw = f.readBytes()
        raw[raw.size - 1] = (raw[raw.size - 1].toInt() xor 1).toByte()
        f.writeBytes(raw)
        assertEquals(BiolockError.tampered, assertFailsWith<BiolockFailure> { openWith(binding) }.error)
        f.writeBytes(byteArrayOf(2, 0, 0))
        assertEquals(BiolockError.tampered, assertFailsWith<BiolockFailure> { store.read("vault") }.error)
    }

    @Test
    fun nothingStoredIsNotEnabled() {
        assertFalse(store.exists("vault"))
        assertEquals(BiolockError.notEnabled, assertFailsWith<BiolockFailure> { store.read("vault") }.error)
        store.delete("vault") // no error
    }

    @Test
    fun deleteRemovesTheBlob() {
        store.seal(encrypt(), "vault", binding, secret())
        store.delete("vault")
        assertFalse(store.exists("vault"))
    }

    @Test
    fun badAccountNamesAreRefused() {
        assertFailsWith<BiolockFailure> { store.exists("../x") }
    }

    @Test
    fun promptErrorsMapToCodes() {
        assertEquals(BiolockError.lockout, Prompt.errorOf(7))
        assertEquals(BiolockError.lockout, Prompt.errorOf(9))
        assertEquals(BiolockError.cancelled, Prompt.errorOf(5))
        assertEquals(BiolockError.cancelled, Prompt.errorOf(10))
        assertEquals(BiolockError.notEnrolled, Prompt.errorOf(11))
        assertEquals(BiolockError.unknown, Prompt.errorOf(999))
    }
}
