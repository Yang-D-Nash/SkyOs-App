package godai.local

import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtLoggingLevel
import ai.onnxruntime.genai.Config
import ai.onnxruntime.genai.Generator
import ai.onnxruntime.genai.GeneratorParams
import ai.onnxruntime.genai.Model
import ai.onnxruntime.genai.Tokenizer
import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Process
import android.os.PowerManager
import android.os.SystemClock
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

/** Local Qwen3 CPU adapter. This is the only generative route in either Android app. */
internal object GodaiDeviceModel {
    // Prime the CPU runtime once, not the graph, model files or a user prompt.
    suspend fun prepareChi(context: Context) {
        kotlinx.coroutines.delay(450)
        withContext(Dispatchers.Default) {
            val power = context.getSystemService(PowerManager::class.java) ?: return@withContext
            if (power.isPowerSaveMode || (Build.VERSION.SDK_INT >= 29 &&
                    power.currentThermalStatus != PowerManager.THERMAL_STATUS_NONE)) return@withContext
            if (!isSupported(context) || GodaiProfile.current(context) == null || !inference.tryLock()) return@withContext
            try {
                ensureActive()
                runtime
            } catch (_: LinkageError) {
                // Optional warm-up; normal submission owns the localized error.
            } catch (cancel: kotlinx.coroutines.CancellationException) {
                throw cancel
            } catch (_: Exception) {
                // No logging of native errors.
            } finally {
                inference.unlock()
            }
        }
    }

    private val runtime by lazy {
        OrtEnvironment.getEnvironment(OrtLoggingLevel.ORT_LOGGING_LEVEL_FATAL).also { it.setTelemetry(false) }
    }
    private val inference = Mutex()
    private const val INPUT_TOKENS = 768
    private const val MIN_RAM = 3_500_000_000L
    private const val MAX_TIME_MS = 120_000L
    private const val FIRST_CONTROL = 151643
    private const val THINK = 151667
    private const val END_THINK = 151668
    private fun session(threads: Int) = """{"model":{"decoder":{"session_options":{"intra_op_num_threads":$threads,"inter_op_num_threads":1,"log_severity_level":4}}}}"""

    fun isSupported(context: Context): Boolean {
        if (!Process.is64Bit() || Build.SUPPORTED_64_BIT_ABIS.none { it == "arm64-v8a" || it == "x86_64" }) return false
        val manager = context.getSystemService(ActivityManager::class.java) ?: return false
        val memory = ActivityManager.MemoryInfo().also(manager::getMemoryInfo)
        return !manager.isLowRamDevice && memory.totalMem >= MIN_RAM && GodaiModelFiles.present(context.assets)
    }

    /** Serialize native sessions. Only caller-owned completed turns can cross requests. */
    suspend fun generate(context: Context, prompt: String,
                         previous: List<Pair<String, String>> = emptyList(),
                         preview: suspend (String, String) -> Unit): String =
        withContext(Dispatchers.Default) {
            require(prompt.isNotBlank() && prompt.toByteArray().size <= GodaiDraft.MAX_BYTES)
            require(!prompt.trimStart().startsWith('#'))
            inference.withLock {
                ensureActive()
                check(isSupported(context))
                checkNotNull(GodaiProfile.current(context))
                val directory = GodaiModelFiles.verifiedDirectory(context)
                ensureActive()
                val profile = checkNotNull(GodaiProfile.current(context))
                preview("", profile.name)
                runtime
                Config(directory.absolutePath).use { config ->
                    config.clearProviders()
                    config.overlay(session(profile.threads))
                    Model(config).use { model ->
                        ensureActive()
                        Tokenizer(model).use { tokenizer ->
                            decode(model, tokenizer, prompt, previous, profile, preview)
                        }
                    }
                }
            }
        }

    // Escape both roles. Never discard the current request to fit older turns.
    private fun plain(text: String) = text.trim().replace("<", "＜").replace(">", "＞")

    private suspend fun format(tokenizer: Tokenizer, prompt: String, previous: List<Pair<String, String>>): IntArray {
        val system = "<|im_start|>system\nYou are Godai by SKYDOWN, a helpful offline assistant. No internet, accounts or external actions. " +
            "Respond in the user’s language unless asked otherwise. Use clear, natural sentences. " +
            "Follow the latest request and keep relevant facts from the conversation. " +
            "Base your answer on evidence. Do not invent details. If unsure, say what is missing. " +
            "Check your conclusion against every constraint. Return only the requested result.<|im_end|>\n"
        val current = "<|im_start|>user\n" + plain(prompt) +
            "<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n"
        // Each segment begins at a fixed ChatML control token. No cross-request token cache.
        fun encode(text: String) = tokenizer.encode(text).use { it.getSequence(0L) }
        if (previous.isEmpty()) return encode(system + current)
        val prefix = encode(system)
        val request = encode(current)
        val reserved = prefix.size + request.size
        require(reserved <= INPUT_TOKENS)
        var remaining = minOf(384, INPUT_TOKENS - reserved)
        val turns = ArrayDeque<IntArray>()
        for ((question, answer) in previous.takeLast(8).asReversed()) {
            currentCoroutineContext().ensureActive()
            if (remaining <= 0 || question.isBlank() || answer.isBlank()) break
            val pair = "<|im_start|>user\n" + plain(question) + "<|im_end|>\n" +
                "<|im_start|>assistant\n" + plain(answer) + "<|im_end|>\n"
            val tokens = encode(pair)
            remaining -= tokens.size
            if (remaining < 0) break
            turns.addFirst(tokens)
        }
        val result = IntArray(reserved + turns.sumOf { it.size })
        prefix.copyInto(result)
        var offset = prefix.size
        for (turn in turns) {
            turn.copyInto(result, offset)
            offset += turn.size
        }
        request.copyInto(result, offset)
        return result
    }

    private suspend fun decode(
        model: Model,
        tokenizer: Tokenizer,
        prompt: String,
        previous: List<Pair<String, String>>,
        profile: GodaiProfile,
        preview: suspend (String, String) -> Unit,
    ): String {
        val tokens = format(tokenizer, prompt, previous)
        val length = tokens.size
        require(length in 1..INPUT_TOKENS)
        return GeneratorParams(model).use { options ->
            options.setSearchOption("max_length", (length + profile.output).toDouble())
            options.setSearchOption("do_sample", true)
            options.setSearchOption("temperature", 0.7)
            options.setSearchOption("top_p", 0.8)
            options.setSearchOption("top_k", 20.0)
            Generator(model, options).use { generator ->
                currentCoroutineContext().ensureActive()
                val start = SystemClock.elapsedRealtime()
                generator.appendTokens(tokens)
                tokenizer.createStream().use { stream ->
                    val text = StringBuilder()
                    var hidden = false
                    var last = 0L
                    var sent = 0
                    for (step in 0 until profile.output) {
                        currentCoroutineContext().ensureActive()
                        check(SystemClock.elapsedRealtime() - start < MAX_TIME_MS)
                        if (generator.isDone) break
                        generator.generateNextToken()
                        currentCoroutineContext().ensureActive()
                        when (val id = generator.getLastTokenInSequence(0L)) {
                            THINK -> hidden = true
                            END_THINK -> hidden = false
                            in 0 until FIRST_CONTROL -> if (!hidden) text.append(stream.decode(id))
                            else -> break
                        }
                        if (hidden || text.length == sent) continue
                        val now = SystemClock.elapsedRealtime()
                        if ((sent == 0 || now - last >= profile.intervalMs) && text.isNotBlank()) {
                            preview(text.toString().trimStart(), profile.name)
                            sent = text.length
                            last = now
                        }
                    }
                    currentCoroutineContext().ensureActive()
                    text.toString().trim()
                }
            }
        }
    }
}
