package com.nash.skyos.util

import kotlinx.coroutines.CancellationException

/** Preserve the original cancellation (including its cause), never map it to UI failure. */
fun rethrowCancellation(error: CancellationException): Nothing = throw error
