package com.nash.skyos.ui.model

import java.lang.ref.WeakReference

/** Identity-only retirement. Does not retain a destroyed view or permit a second cleanup. */
internal class WebViewRetirement {
    private val retired = mutableListOf<WeakReference<Any>>()
    @Synchronized fun isRetired(view: Any): Boolean = retired.any { it.get() === view }
    @Synchronized fun retire(view: Any): Boolean {
        retired.removeAll { it.get() == null }
        if (isRetired(view)) return false
        retired += WeakReference(view)
        return true
    }
}
