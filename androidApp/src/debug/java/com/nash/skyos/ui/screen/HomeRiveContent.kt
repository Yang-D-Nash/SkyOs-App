package com.nash.skyos.ui.screen

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import app.rive.Fit
import app.rive.RenderContextStatus
import app.rive.Result
import app.rive.Rive
import app.rive.RiveFileSource
import app.rive.RiveFocusMode
import app.rive.RiveFrameRate
import app.rive.RivePointerInputMode
import app.rive.RiveSemanticsMode
import app.rive.ViewModelSource
import app.rive.rememberArtboardResult
import app.rive.rememberRiveFile
import app.rive.rememberRiveWorkerOrNull
import app.rive.rememberStateMachineResult
import app.rive.rememberViewModelInstanceResult
import com.nash.skyos.R
import com.nash.skyos.ui.model.HomeRiveInputs
import kotlinx.coroutines.CancellationException

/** Resource ownership stays in the runtime's remembered helpers, including cancellation/disposal. */
@Composable
internal fun HomeRiveContent(inputs: HomeRiveInputs, modifier: Modifier, onFailure: () -> Unit) {
    val workerError = remember { mutableStateOf<Throwable?>(null) }
    val worker = rememberRiveWorkerOrNull(workerError, autoPoll = inputs.active)
    if (worker == null || workerError.value != null) {
        SideEffect(onFailure)
        return
    }
    val renderStatus by worker.renderContextStatus.collectAsStateWithLifecycle()
    if (renderStatus == RenderContextStatus.Lost) {
        SideEffect(onFailure)
        return
    }
    val fileResult = rememberRiveFile(RiveFileSource.RawRes.from(R.raw.skydown_home_world), worker)
    if (fileResult is Result.Error) { SideEffect(onFailure); return }
    val file = (fileResult as? Result.Success)?.value ?: return
    val artboardResult = rememberArtboardResult(file, "SkydownLightWorld")
    if (artboardResult is Result.Error) { SideEffect(onFailure); return }
    val artboard = (artboardResult as? Result.Success)?.value ?: return
    val machineResult = rememberStateMachineResult(artboard, "LightWorld")
    if (machineResult is Result.Error) { SideEffect(onFailure); return }
    val machine = (machineResult as? Result.Success)?.value ?: return
    val source = remember { ViewModelSource.Named("LightWorldState").namedInstance("Default") }
    val instanceResult = rememberViewModelInstanceResult(file, source)
    if (instanceResult is Result.Error) { SideEffect(onFailure); return }
    val instance = (instanceResult as? Result.Success)?.value ?: return
    var lastInputs by remember(instance) { mutableStateOf<HomeRiveInputs?>(null) }
    var bound by remember(instance) { mutableStateOf(false) }
    LaunchedEffect(instance, inputs) {
        try {
            inputs.changesSince(lastInputs).forEach { (path, value) -> instance.setBoolean(path, value) }
            lastInputs = inputs
            bound = true
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: Exception) {
            onFailure()
        }
    }
    if (bound) {
        Rive(file, modifier, playing = inputs.active, artboard = artboard, stateMachine = machine,
            viewModelInstance = instance, fit = Fit.Cover(), pointerInputMode = RivePointerInputMode.PassThrough,
            frameRate = RiveFrameRate.Capped(30f), semantics = RiveSemanticsMode.Off, focus = RiveFocusMode.Off)
    }
}
