package com.nash.skyos.data

import android.content.ContentResolver
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import java.io.ByteArrayOutputStream
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Bereitet ein vom Owner gewähltes Foto für die Personen-Auswahl vor: Referenz (lange Seite höchstens 1536 px,
 * JPEG ≤ 4 MB) und quadratisches Vorschaubild (256 px, JPEG ≤ 256 KB). Durch das Neukodieren fallen Metadaten
 * (z. B. Ort) weg; ImageDecoder berücksichtigt die Ausrichtung. Nur im Speicher, nichts wird lokal abgelegt.
 */
object AiPersonaImagePreparer {
    class Prepared(val reference: ByteArray, val preview: ByteArray)

    fun prepare(contentResolver: ContentResolver, uri: Uri): Prepared? = runCatching {
        val bitmap = decode(contentResolver, uri, maxSide = 1536)
        try {
            val reference = jpeg(bitmap, maxBytes = 4 * 1024 * 1024) ?: return null
            val side = min(bitmap.width, bitmap.height)
            val square = Bitmap.createBitmap(bitmap, (bitmap.width - side) / 2, (bitmap.height - side) / 2, side, side)
            val small = Bitmap.createScaledBitmap(square, min(256, side), min(256, side), true)
            val preview = try { jpeg(small, maxBytes = 256 * 1024) } finally {
                if (small !== square) small.recycle()
                if (square !== bitmap) square.recycle()
            } ?: return null
            Prepared(reference, preview)
        } finally {
            bitmap.recycle()
        }
    }.getOrNull()

    private fun decode(contentResolver: ContentResolver, uri: Uri, maxSide: Int): Bitmap =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(contentResolver, uri)) { decoder, info, _ ->
                val largest = max(info.size.width, info.size.height)
                if (largest > maxSide) {
                    val scale = maxSide.toFloat() / largest
                    decoder.setTargetSize((info.size.width * scale).roundToInt().coerceAtLeast(1),
                        (info.size.height * scale).roundToInt().coerceAtLeast(1))
                }
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
        } else {
            val raw = contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it) }
                ?: error("image_unreadable")
            val largest = max(raw.width, raw.height)
            if (largest <= maxSide) raw else {
                val scale = maxSide.toFloat() / largest
                Bitmap.createScaledBitmap(raw, (raw.width * scale).roundToInt(), (raw.height * scale).roundToInt(), true)
                    .also { raw.recycle() }
            }
        }

    private fun jpeg(bitmap: Bitmap, maxBytes: Int): ByteArray? {
        for (quality in listOf(88, 80, 70, 60, 50)) {
            val bytes = ByteArrayOutputStream().use { out ->
                bitmap.compress(Bitmap.CompressFormat.JPEG, quality, out)
                out.toByteArray()
            }
            if (bytes.size <= maxBytes) return bytes
        }
        return null
    }
}
