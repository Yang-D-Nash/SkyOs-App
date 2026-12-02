package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue

/**
 * Calls [onChange] only when [key] differs from the last saved key.
 * A plain LaunchedEffect(key) also fires when a screen or LazyColumn item re-enters composition
 * (back navigation, scrolling, rotation) and would discard a saved result page.
 */
@Composable
fun SkydownResetOnRealChange(key: String, onChange: () -> Unit) {
    var savedKey by rememberSaveable { mutableStateOf(key) }
    LaunchedEffect(key) {
        if (savedKey != key) {
            savedKey = key
            onChange()
        }
    }
}
