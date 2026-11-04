package com.nash.skyos.data.motion

import android.content.Context
import app.rive.runtime.kotlin.core.Rive
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

/** No startup provider: JNI is initialized only after an eligible Home scene is visible. */
internal object HomeRiveRuntime {
    private val lock = Mutex()
    private var initialized = false

    suspend fun initialize(context: Context) = withContext(Dispatchers.Default) {
        lock.withLock {
            if (!initialized) {
                Rive.init(context.applicationContext)
                initialized = true
            }
        }
    }
}
