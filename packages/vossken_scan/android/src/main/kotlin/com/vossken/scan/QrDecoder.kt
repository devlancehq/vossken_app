package com.vossken.scan

import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.ReaderException
import com.google.zxing.common.HybridBinarizer
import com.google.zxing.qrcode.QRCodeReader
import java.nio.ByteBuffer

/** Longest text handed back (UTF-8 bytes); the Dart side checks the same limit again. */
const val MAX_SCAN_BYTES = 2048

/** The result of one frame. */
sealed interface Decoded {
    data class Text(val text: String) : Decoded
    /** A QR code was read but its text is longer than [MAX_SCAN_BYTES]: never handed back. */
    data object TooLarge : Decoded
}

/**
 * QR codes only (no other ZXing format), from the luminance (Y) plane of a camera frame. Pure
 * JVM code, so it is unit-tested without a device. Nothing here keeps or logs a frame or a text.
 */
object QrDecoder {
    private val hints = mapOf(
        DecodeHintType.POSSIBLE_FORMATS to listOf(BarcodeFormat.QR_CODE),
        DecodeHintType.CHARACTER_SET to "UTF-8",
    )

    /** Decodes [luma] (`width * height` bytes, row by row); null = no QR code in this frame. */
    fun decode(luma: ByteArray, width: Int, height: Int): Decoded? {
        val source = PlanarYUVLuminanceSource(luma, width, height, 0, 0, width, height, false)
        val reader = QRCodeReader()
        val text = try {
            reader.decode(BinaryBitmap(HybridBinarizer(source)), hints).text
        } catch (_: ReaderException) {
            return null
        } finally {
            reader.reset()
        }
        return if (fits(text)) Decoded.Text(text) else Decoded.TooLarge
    }

    fun fits(text: String): Boolean = text.toByteArray(Charsets.UTF_8).size <= MAX_SCAN_BYTES

    /**
     * Copies the Y plane into [out] (`width * height` bytes), dropping row padding. The caller
     * zeroes [out] after decoding.
     */
    fun copyLuma(plane: ByteBuffer, rowStride: Int, pixelStride: Int, width: Int, height: Int, out: ByteArray) {
        require(out.size >= width * height)
        val src = plane.duplicate()
        if (pixelStride == 1 && rowStride == width) {
            src.position(0)
            src.get(out, 0, width * height)
            return
        }
        for (row in 0 until height) {
            val base = row * rowStride
            for (col in 0 until width) {
                out[row * width + col] = src.get(base + col * pixelStride)
            }
        }
    }
}
