package com.vossken.scan

import com.google.zxing.BarcodeFormat
import com.google.zxing.EncodeHintType
import com.google.zxing.oned.Code128Writer
import com.google.zxing.qrcode.QRCodeWriter
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel
import java.nio.ByteBuffer
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class QrDecoderTest {
    private val size = 400

    /** A camera-like Y plane: black modules = 0, white = 255. */
    private fun qrLuma(text: String): ByteArray {
        val hints = mapOf(
            EncodeHintType.CHARACTER_SET to "UTF-8",
            EncodeHintType.ERROR_CORRECTION to ErrorCorrectionLevel.L,
            EncodeHintType.MARGIN to 4,
        )
        val m = QRCodeWriter().encode(text, BarcodeFormat.QR_CODE, size, size, hints)
        return ByteArray(size * size) { i -> if (m[i % size, i / size]) 0 else -1 }
    }

    @Test
    fun decodesAServerLink() {
        val link = "vossken://server?url=https%3A%2F%2Fvault.example.org&pin=sha256%2FAAAA"
        assertEquals(Decoded.Text(link), QrDecoder.decode(qrLuma(link), size, size))
    }

    @Test
    fun decodesUtf8() {
        val text = "otpauth://totp/Bäckerei:ünal?secret=JBSWY3DPEHPK3PXP"
        assertEquals(Decoded.Text(text), QrDecoder.decode(qrLuma(text), size, size))
    }

    @Test
    fun blankFrameIsNoCode() {
        assertNull(QrDecoder.decode(ByteArray(size * size) { -1 }, size, size))
    }

    @Test
    fun otherBarcodeFormatsAreIgnored() {
        val m = Code128Writer().encode("vossken://server", BarcodeFormat.CODE_128, size, 100)
        val luma = ByteArray(size * size) { i ->
            val y = i / size
            if (y in 150 until 250 && m[i % size, y - 150]) 0 else -1
        }
        assertNull(QrDecoder.decode(luma, size, size))
    }

    @Test
    fun overTheLimitIsTooLargeAndTheLimitItselfFits() {
        val big = "a".repeat(MAX_SCAN_BYTES + 1)
        val luma = ByteArray(800 * 800)
        val m = QRCodeWriter().encode(
            big, BarcodeFormat.QR_CODE, 800, 800,
            mapOf(EncodeHintType.ERROR_CORRECTION to ErrorCorrectionLevel.L),
        )
        for (i in luma.indices) luma[i] = if (m[i % 800, i / 800]) 0 else -1
        assertEquals(Decoded.TooLarge, QrDecoder.decode(luma, 800, 800))

        assertTrue(QrDecoder.fits("a".repeat(MAX_SCAN_BYTES)))
        assertFalse(QrDecoder.fits("é".repeat(MAX_SCAN_BYTES / 2 + 1)))
    }

    @Test
    fun copyLumaDropsRowPaddingAndPixelStride() {
        // 3×2 image, row stride 5, pixel stride 2: values at 0,2,4 of each row.
        val plane = ByteBuffer.wrap(byteArrayOf(1, 0, 2, 0, 3, 4, 0, 5, 0, 6))
        val out = ByteArray(6)
        QrDecoder.copyLuma(plane, rowStride = 5, pixelStride = 2, width = 3, height = 2, out = out)
        assertContentEquals(byteArrayOf(1, 2, 3, 4, 5, 6), out)
    }

    @Test
    fun copyLumaTightPlane() {
        val plane = ByteBuffer.wrap(byteArrayOf(9, 8, 7, 6))
        val out = ByteArray(4)
        QrDecoder.copyLuma(plane, rowStride = 2, pixelStride = 1, width = 2, height = 2, out = out)
        assertContentEquals(byteArrayOf(9, 8, 7, 6), out)
    }
}
