package com.nash.skyos.data

import java.io.ByteArrayOutputStream
import java.io.DataOutputStream
import java.security.MessageDigest

internal data class ArtistPageRawTimestamp(val seconds: Long, val nanoseconds: Int)
internal data class ArtistPageRawGeoPoint(val latitude: Double, val longitude: Double)
internal data class ArtistPageRawReference(val path: String)

/** Type-tagged, ordered, length-delimited raw values. Tokens are local and never cross-platform data. */
internal object ArtistPageRawFingerprint {
    fun token(data: Map<String, Any?>?): String? = data?.let {
        runCatching {
            val bytes = ByteArrayOutputStream()
            DataOutputStream(bytes).use { stream -> write(stream, it) }
            MessageDigest.getInstance("SHA-256").digest(bytes.toByteArray()).joinToString("") { byte -> "%02x".format(byte.toInt() and 255) }
        }.getOrNull()
    }
    private fun text(stream: DataOutputStream, value: String) {
        // UTF-16 code units preserve the exact String, including any unpaired surrogate.
        stream.writeInt(value.length); value.forEach { stream.writeChar(it.code) }
    }
    private fun write(stream: DataOutputStream, value: Any?) {
        when (value) {
            null -> stream.writeByte(0)
            is Boolean -> { stream.writeByte(1); stream.writeBoolean(value) }
            is String -> { stream.writeByte(2); text(stream, value) }
            is Byte, is Short, is Int, is Long -> { stream.writeByte(3); stream.writeLong((value as Number).toLong()) }
            is Float, is Double -> { stream.writeByte(4); stream.writeLong((value as Number).toDouble().toRawBits()) }
            is Map<*, *> -> {
                require(value.keys.all { it is String })
                stream.writeByte(5); stream.writeInt(value.size)
                value.keys.map { it as String }.sorted().forEach { key -> text(stream, key); write(stream, value[key]) }
            }
            is List<*> -> { stream.writeByte(6); stream.writeInt(value.size); value.forEach { write(stream, it) } }
            is ArtistPageRawTimestamp -> { stream.writeByte(7); stream.writeLong(value.seconds); stream.writeInt(value.nanoseconds) }
            is ArtistPageRawGeoPoint -> { stream.writeByte(8); stream.writeLong(value.latitude.toRawBits()); stream.writeLong(value.longitude.toRawBits()) }
            is ArtistPageRawReference -> { stream.writeByte(9); text(stream, value.path) }
            is ByteArray -> { stream.writeByte(10); stream.writeInt(value.size); stream.write(value) }
            else -> error("Unsupported raw value")
        }
    }
}
