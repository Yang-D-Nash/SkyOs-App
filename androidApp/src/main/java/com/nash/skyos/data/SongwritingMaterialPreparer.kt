package com.nash.skyos.data

import android.content.ContentResolver
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.media.MediaMuxer
import android.net.Uri
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Macht Fotos, Sprachmemos und Videos klein genug für den Co-Writer (Callable-Limit 10 MB). iOS-Gegenstück:
 * SongwritingMaterialPreparer.swift. Fotos → JPEG ≤ 1600 px; Audio → Original, wenn klein genug, sonst die
 * ersten 5 Minuten der AAC-Spur als M4A; Video → Ton + 3 Standbilder. Alles auf Dispatchers.IO.
 */
class SongwritingMaterialPreparer(private val resolver: ContentResolver, private val cacheDir: File) {
    class PrepareException(message: String) : Exception(message)

    suspend fun image(uri: Uri, label: String): CoWriterMedia = withContext(Dispatchers.IO) {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        val longest = maxOf(bounds.outWidth, bounds.outHeight).coerceAtLeast(1)
        var sample = 1
        while (longest / (sample * 2) >= MAX_EDGE) sample *= 2
        val decoded = resolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = sample })
        } ?: throw PrepareException("Das Foto konnte nicht gelesen werden.")
        CoWriterMedia(CoWriterMediaKind.Image, false, jpeg(decoded), "image/jpeg", label)
    }

    suspend fun audio(uri: Uri, label: String): CoWriterMedia = withContext(Dispatchers.IO) {
        val type = resolver.getType(uri)?.lowercase().orEmpty()
        val size = resolver.openFileDescriptor(uri, "r")?.use { it.statSize } ?: -1L
        if (type in DIRECT_AUDIO_TYPES && size in 1..MAX_AUDIO_BYTES) {
            val bytes = resolver.openInputStream(uri)?.use { it.readBytes() }
                ?: throw PrepareException("Das Sprachmemo konnte nicht gelesen werden.")
            return@withContext CoWriterMedia(CoWriterMediaKind.Audio, false, bytes, normalizedAudioType(type), label)
        }
        CoWriterMedia(CoWriterMediaKind.Audio, false, trimmedAac(uri), "audio/mp4", label)
    }

    /** Video → bis zu 3 Standbilder (15/50/85 %) + Ton (falls AAC-Spur vorhanden). */
    suspend fun video(uri: Uri, label: String): List<CoWriterMedia> = withContext(Dispatchers.IO) {
        val media = mutableListOf<CoWriterMedia>()
        val retriever = MediaMetadataRetriever()
        try {
            resolver.openFileDescriptor(uri, "r")?.use { descriptor ->
                retriever.setDataSource(descriptor.fileDescriptor)
                val durationUs = (retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                    ?.toLongOrNull() ?: 0L) * 1000
                listOf(0.15, 0.5, 0.85).forEachIndexed { index, fraction ->
                    val frame = if (durationUs > 0) retriever.getFrameAtTime((durationUs * fraction).toLong(),
                        MediaMetadataRetriever.OPTION_CLOSEST_SYNC) else null
                    if (frame != null) media += CoWriterMedia(CoWriterMediaKind.Image, true, jpeg(frame), "image/jpeg",
                        "$label · Bild ${index + 1}")
                }
            } ?: throw PrepareException("Die Datei konnte nicht geöffnet werden.")
        } finally { retriever.release() }
        runCatching { trimmedAac(uri) }.getOrNull()?.let {
            media += CoWriterMedia(CoWriterMediaKind.Audio, true, it, "audio/mp4", "$label · Ton")
        }
        if (media.isEmpty()) throw PrepareException("Das Video konnte nicht gelesen werden.")
        media
    }

    private fun jpeg(source: Bitmap): ByteArray {
        val scale = minOf(1f, MAX_EDGE.toFloat() / maxOf(source.width, source.height).coerceAtLeast(1))
        val bitmap = if (scale < 1f) Bitmap.createScaledBitmap(source, (source.width * scale).toInt().coerceAtLeast(1),
            (source.height * scale).toInt().coerceAtLeast(1), true) else source
        for (quality in listOf(80, 65, 50)) {
            val out = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.JPEG, quality, out)
            if (out.size() <= MAX_IMAGE_BYTES) return out.toByteArray()
        }
        throw PrepareException("Das Bild ist zu groß.")
    }

    /** Kopiert die ersten 5 Minuten der AAC-Tonspur ohne Neukodierung in eine M4A-Datei. */
    private fun trimmedAac(uri: Uri): ByteArray {
        val extractor = MediaExtractor()
        val output = File.createTempFile("cowriter", ".m4a", cacheDir)
        try {
            resolver.openFileDescriptor(uri, "r")?.use { extractor.setDataSource(it.fileDescriptor) }
                ?: throw PrepareException("Die Datei konnte nicht geöffnet werden.")
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME) == MediaFormat.MIMETYPE_AUDIO_AAC
            } ?: throw PrepareException("Keine passende Tonspur gefunden (AAC erwartet).")
            extractor.selectTrack(track)
            val muxer = MediaMuxer(output.path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            try {
                val target = muxer.addTrack(extractor.getTrackFormat(track))
                muxer.start()
                val buffer = ByteBuffer.allocate(1 shl 18)
                val info = android.media.MediaCodec.BufferInfo()
                while (true) {
                    val size = extractor.readSampleData(buffer, 0)
                    if (size < 0 || extractor.sampleTime > MAX_AUDIO_US) break
                    info.set(0, size, extractor.sampleTime, extractor.sampleFlags)
                    muxer.writeSampleData(target, buffer, info)
                    extractor.advance()
                }
                muxer.stop()
            } finally { muxer.release() }
            val bytes = output.readBytes()
            if (bytes.size > MAX_AUDIO_BYTES) throw PrepareException("Die Tonspur ist zu groß – nimm einen kürzeren Ausschnitt.")
            return bytes
        } finally {
            extractor.release()
            output.delete()
        }
    }

    private fun normalizedAudioType(type: String) = when (type) {
        "audio/m4a", "audio/x-m4a", "audio/aac", "audio/mp4" -> "audio/mp4"
        "audio/mp3" -> "audio/mpeg"
        "audio/x-wav" -> "audio/wav"
        else -> type
    }

    companion object {
        const val MAX_EDGE = 1600
        const val MAX_IMAGE_BYTES = 1_500_000
        const val MAX_AUDIO_BYTES = 5_800_000L
        const val MAX_AUDIO_US = 300_000_000L
        private val DIRECT_AUDIO_TYPES = setOf("audio/mp4", "audio/m4a", "audio/x-m4a", "audio/aac", "audio/mpeg",
            "audio/mp3", "audio/wav", "audio/x-wav", "audio/ogg", "audio/webm")
    }
}
