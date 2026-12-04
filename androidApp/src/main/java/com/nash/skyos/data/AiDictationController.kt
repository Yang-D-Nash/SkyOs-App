package com.nash.skyos.data

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import java.util.Locale

enum class AiDictationFailure { PermissionDenied, Unavailable }

/**
 * Diktat für den KI-Chat (iOS gleich): Sprache wird live in Text umgewandelt und landet editierbar im Entwurf.
 * Nichts wird automatisch gesendet; on-device-Erkennung wird bevorzugt. SpeechRecognizer ist IPC und blockiert nicht.
 */
class AiDictationController(private val context: Context) {
    var isListening by mutableStateOf(false)
        private set
    /** Eingangspegel 0…1 für eine ruhige Pegelanzeige. */
    var level by mutableFloatStateOf(0f)
        private set
    var failure by mutableStateOf<AiDictationFailure?>(null)

    private var recognizer: SpeechRecognizer? = null
    private var usesOnDevice = false
    private var session = 0
    private var onTranscript: ((String) -> Unit)? = null

    fun start(onTranscript: (String) -> Unit) {
        if (isListening) return
        this.onTranscript = onTranscript
        failure = null
        val onDevice = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            SpeechRecognizer.isOnDeviceRecognitionAvailable(context)
        if (!onDevice && !SpeechRecognizer.isRecognitionAvailable(context)) {
            failure = AiDictationFailure.Unavailable
            return
        }
        listen(onDevice)
    }

    /** Aufnahme beenden; das finale Ergebnis kommt noch an. */
    fun stop() {
        recognizer?.stopListening()
        isListening = false
        level = 0f
    }

    /** Beim Senden: beenden und späte Ergebnisse verwerfen, damit der geleerte Entwurf leer bleibt. */
    fun cancel() {
        session++
        recognizer?.cancel()
        isListening = false
        level = 0f
    }

    fun release() {
        cancel()
        recognizer?.destroy()
        recognizer = null
    }

    private fun listen(onDevice: Boolean) {
        recognizer?.destroy()
        usesOnDevice = onDevice
        val token = ++session
        val next = if (onDevice && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            SpeechRecognizer.createOnDeviceSpeechRecognizer(context)
        } else {
            SpeechRecognizer.createSpeechRecognizer(context)
        }
        recognizer = next
        next.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {}
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {
                if (token == session && isListening) level = ((rmsdB + 2f) / 12f).coerceIn(0f, 1f)
            }
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {
                if (token == session) { isListening = false; level = 0f }
            }
            override fun onError(error: Int) {
                if (token != session) return
                isListening = false
                level = 0f
                when (error) {
                    SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED, SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE ->
                        if (usesOnDevice && SpeechRecognizer.isRecognitionAvailable(context)) listen(onDevice = false)
                        else failure = AiDictationFailure.Unavailable
                    SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> failure = AiDictationFailure.PermissionDenied
                    SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT, SpeechRecognizer.ERROR_CLIENT -> Unit
                    else -> failure = AiDictationFailure.Unavailable
                }
            }
            override fun onResults(results: Bundle?) = deliver(token, results)
            override fun onPartialResults(partialResults: Bundle?) = deliver(token, partialResults)
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault().toLanguageTag())
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
        }
        isListening = true
        next.startListening(intent)
    }

    private fun deliver(token: Int, bundle: Bundle?) {
        if (token != session) return
        val text = bundle?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()?.trim()
        if (!text.isNullOrEmpty()) onTranscript?.invoke(text)
    }
}
