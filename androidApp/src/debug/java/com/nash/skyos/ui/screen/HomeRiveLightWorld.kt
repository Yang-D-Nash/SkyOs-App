package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Box
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.clearAndSetSemantics
import com.nash.skyos.data.motion.HomeRiveRuntime
import com.nash.skyos.ui.component.rememberSkydownMotionEnvironment
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.model.HomeRiveInputs
import com.nash.skyos.ui.model.HomeRiveMotionPolicy
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import kotlinx.coroutines.CancellationException

internal const val HomeRivePilotEnabled = true

/** A retained decoration behind the existing text scrim; never a control or loading gate. */
@Composable
internal fun HomeRiveLightWorld(pressed: Boolean, modifier: Modifier = Modifier) {
    val environment = rememberSkydownMotionEnvironment()
    val reduceMotion = rememberSkydownReduceMotion()
    val host = LocalView.current
    val context = LocalContext.current.applicationContext
    var visible by remember(host) { mutableStateOf(false) }
    var requested by remember { mutableStateOf(false) }
    var initialized by remember { mutableStateOf(false) }
    var contentMounted by remember { mutableStateOf(false) }
    var failed by remember { mutableStateOf(false) }
    val decision = HomeRiveMotionPolicy.resolve(
        HomeRivePilotEnabled, visible, environment.foreground, reduceMotion, environment.lowPower)
    LaunchedEffect(decision.canInitialize) {
        if (decision.canInitialize) requested = true
    }
    LaunchedEffect(requested) {
        if (!requested) return@LaunchedEffect
        try {
            HomeRiveRuntime.initialize(context)
            initialized = true
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: LinkageError) {
            failed = true
        } catch (_: Exception) {
            failed = true
        }
    }
    Box(modifier.clipToBounds().clearAndSetSemantics {}.onGloballyPositioned { coordinates ->
        val bounds = coordinates.boundsInWindow()
        visible = !bounds.isEmpty && bounds.right > 0f && bounds.bottom > 0f &&
            bounds.left < host.width && bounds.top < host.height
    }) {
        if (initialized && !failed && (contentMounted || decision.canInitialize)) {
            SideEffect { contentMounted = true }
            HomeRiveContent(
                HomeRiveInputs.presentation(pressed,
                    !MaterialTheme.colorScheme.skydownIsDarkPalette(), decision.playing),
                Modifier.matchParentSize().alpha(if (decision.showLayer) 1f else 0f),
                onFailure = { failed = true },
            )
        }
    }
}
