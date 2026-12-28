package com.vossken.files

import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream

/** More than the allowed number of bytes were offered. */
class TooLargeException : IOException()

/** Stream copies with a size limit. Plain JVM code, so it is unit-tested without Android. */
object BoundedCopy {
    private const val BUFFER = 64 * 1024

    /**
     * Copies [input] to [output] and returns the byte count. Throws [TooLargeException] as soon
     * as more than [maxBytes] arrive (nothing more is read). Closes neither stream.
     */
    fun copy(input: InputStream, output: OutputStream, maxBytes: Long): Long {
        val buffer = ByteArray(BUFFER)
        var total = 0L
        while (true) {
            val n = input.read(buffer)
            if (n < 0) return total
            total += n
            if (total > maxBytes) throw TooLargeException()
            output.write(buffer, 0, n)
        }
    }

    /**
     * Copies [input] into [target] (created or replaced). On any failure [target] is deleted,
     * so a half-written or too-large copy never stays behind.
     */
    fun intoFile(input: InputStream, target: File, maxBytes: Long) {
        try {
            target.outputStream().use { copy(input, it, maxBytes) }
        } catch (e: Exception) {
            target.delete()
            throw e
        }
    }
}
