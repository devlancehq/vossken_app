package com.vossken.files

import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.io.InputStream
import kotlin.io.path.createTempDirectory
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse

class BoundedCopyTest {
    private fun bytes(n: Int) = ByteArray(n) { (it % 251).toByte() }

    @Test
    fun copiesUpToTheLimitExactly() {
        val data = bytes(200_000)
        val out = ByteArrayOutputStream()
        assertEquals(200_000L, BoundedCopy.copy(ByteArrayInputStream(data), out, 200_000))
        assertContentEquals(data, out.toByteArray())
    }

    @Test
    fun oneByteOverTheLimitFails() {
        assertFailsWith<TooLargeException> {
            BoundedCopy.copy(ByteArrayInputStream(bytes(1001)), ByteArrayOutputStream(), 1000)
        }
    }

    @Test
    fun tooLargeOrBrokenInputLeavesNoFile() {
        val dir: File = createTempDirectory().toFile()
        try {
            val target = File(dir, "copy")
            assertFailsWith<TooLargeException> {
                BoundedCopy.intoFile(ByteArrayInputStream(bytes(10)), target, 5)
            }
            assertFalse(target.exists())

            val broken = object : InputStream() {
                var n = 0
                override fun read(): Int = if (n++ < 3) 1 else throw IOException()
            }
            assertFailsWith<IOException> { BoundedCopy.intoFile(broken, target, 100) }
            assertFalse(target.exists())
        } finally {
            dir.deleteRecursively()
        }
    }
}
