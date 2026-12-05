package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.StreamResponse
import java.util.UUID
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.buffer
import org.reactivestreams.Subscriber
import org.reactivestreams.Subscription
import com.nash.skyos.util.AppLanguage

/** Default text transport via AiChatClient. No automatic retry or direct-provider fallback. */
class ServerStreamingAiTextClient(
    private val transport: (Map<String, Any>) -> Flow<Event>,
) : AiTextService {
    sealed interface Event {
        data class Delta(val text: String) : Event
        data class Result(val payload: Map<*, *>) : Event
    }
    override val delivery = AiTextDelivery.Streaming

    constructor(functions: FirebaseFunctions) : this({ request ->
        callbackFlow {
            var subscription: Subscription? = null
            functions.getHttpsCallable("generateAiText").stream(request).subscribe(object : Subscriber<StreamResponse> {
                override fun onSubscribe(value: Subscription) {
                    subscription = value
                    value.request(1)
                }
                override fun onNext(value: StreamResponse) {
                    try {
                        val event = when (value) {
                            is StreamResponse.Message -> {
                                val delta = (value.message.data as? Map<*, *>)?.get("delta") as? String
                                    ?: error("Invalid AI stream chunk")
                                Event.Delta(delta)
                            }
                            is StreamResponse.Result -> Event.Result(value.result.data as? Map<*, *>
                                ?: error("Invalid AI stream response"))
                            else -> error("Unknown AI stream event")
                        }
                        // Bounded channel: fail visibly instead of silently losing text pieces.
                        if (trySend(event).isFailure) {
                            subscription?.cancel()
                            close(IllegalStateException("AI stream delivery interrupted"))
                        } else subscription?.request(1)
                    } catch (error: Exception) {
                        subscription?.cancel()
                        close(error)
                    }
                }
                override fun onError(error: Throwable) { close(error) }
                override fun onComplete() { close() }
            })
            awaitClose { subscription?.cancel() }
        }.buffer(64)
    })

    override suspend fun generateText(prompt: String, mode: String, aiLevel: String,
                                      onPartial: (String) -> Unit): AiGeneratedTextResult =
        generateText(prompt, mode, aiLevel, null, onPartial)

    override suspend fun generateText(prompt: String, mode: String, aiLevel: String, workspace: AiWorkspaceSelection?,
                                      onPartial: (String) -> Unit): AiGeneratedTextResult {
        val prompt = prompt.trim()
        require(prompt.isNotEmpty() && prompt.length <= AiTextContextBuilder.MaximumRequestCharacters)
        require(mode in setOf("general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept"))
        require(aiLevel in setOf("standard", "advanced", "pro"))
        currentCoroutineContext().ensureActive()
        val accumulator = ServerAiStreamAccumulator()
        var result: AiGeneratedTextResult? = null
        val request = buildMap<String, Any> {
            put("prompt", prompt); put("mode", mode); put("aiLevel", aiLevel); put("requestId", UUID.randomUUID().toString())
            put("appLanguage", AppLanguage.code)
            workspace?.let { selection ->
                put("sessionId", selection.sessionId.uppercase())
                selection.projectId?.let { put("projectId", it) }
                selection.assistantId?.let { put("assistantId", it) }
            }
        }
        transport(request).collect { event ->
            currentCoroutineContext().ensureActive()
            when (event) {
                is Event.Delta -> {
                    val text = accumulator.append(event.text)
                    if (event.text.isNotEmpty()) onPartial(text)
                }
                is Event.Result -> {
                    val validated = ServerBackedAiTextClient.parseResponse(event.payload)
                    accumulator.finish(validated.text)
                    result = validated
                }
            }
        }
        currentCoroutineContext().ensureActive()
        return result ?: error("Missing AI stream completion")
    }
}
