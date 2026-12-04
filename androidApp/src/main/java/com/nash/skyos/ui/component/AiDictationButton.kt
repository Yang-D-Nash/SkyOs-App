package com.nash.skyos.ui.component

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import com.nash.skyos.R
import com.nash.skyos.data.AiDictationController
import com.nash.skyos.data.AiDictationFailure

/** Lebt so lange wie der Composer; gibt den Recognizer beim Verlassen frei. */
@Composable
fun rememberAiDictationController(): AiDictationController {
    val context = LocalContext.current.applicationContext
    val controller = remember(context) { AiDictationController(context) }
    DisposableEffect(controller) { onDispose { controller.release() } }
    return controller
}

/**
 * Mikrofon im KI-Composer (iOS gleich): tippen, sprechen, Text erscheint live im Entwurf.
 * Während der Aufnahme zeigt ein ruhiger Pegel aus drei Strichen die echte Lautstärke – keine Endlosanimation.
 */
@Composable
fun AiDictationButton(
    controller: AiDictationController,
    onStart: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.primary
    val permission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) onStart() else controller.failure = AiDictationFailure.PermissionDenied
    }
    val toggle: () -> Unit = {
        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        when {
            controller.isListening -> controller.stop()
            ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED -> onStart()
            else -> permission.launch(Manifest.permission.RECORD_AUDIO)
        }
    }
    if (controller.isListening) {
        val interaction = remember { MutableInteractionSource() }
        val description = stringResource(R.string.ai_dictation_stop_a11y)
        Box(
            modifier
                .size(48.dp)
                .testTag("ai.composer.dictation")
                .skydownPressable(interactionSource = interaction)
                .background(accent.copy(alpha = 0.14f), CircleShape)
                .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = toggle)
                .semantics { contentDescription = description },
            contentAlignment = Alignment.Center,
        ) { AiDictationLevelBars(controller.level) }
    } else {
        SkydownPremiumIconAction(
            icon = Icons.Filled.Mic,
            contentDescription = stringResource(R.string.ai_dictation_start_a11y),
            onClick = toggle,
            modifier = modifier.testTag("ai.composer.dictation"),
            accent = accent,
            size = 48.dp,
            iconSize = 19.dp,
        )
    }
    controller.failure?.let { failure -> AiDictationFailureDialog(failure, onDismiss = { controller.failure = null }) }
}

/** Drei Striche, deren Höhe dem Eingangspegel folgt; Reduce Motion = ohne Feder. */
@Composable
private fun AiDictationLevelBars(level: Float) {
    val reduceMotion = rememberSkydownReduceMotion()
    val accent = MaterialTheme.colorScheme.primary
    Row(horizontalArrangement = Arrangement.spacedBy(3.dp), verticalAlignment = Alignment.CenterVertically) {
        listOf(0.7f, 1f, 0.7f).forEachIndexed { index, weight ->
            val height by animateDpAsState(
                targetValue = (6f + 14f * level * weight).dp,
                animationSpec = if (reduceMotion) snap() else spring(dampingRatio = 0.9f, stiffness = 900f),
                label = "aiDictationBar$index",
            )
            Box(Modifier.width(3.5.dp).height(height).background(accent, CircleShape))
        }
    }
}

@Composable
private fun AiDictationFailureDialog(failure: AiDictationFailure, onDismiss: () -> Unit) {
    val context = LocalContext.current
    val denied = failure == AiDictationFailure.PermissionDenied
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(if (denied) R.string.ai_dictation_denied_title else R.string.ai_dictation_unavailable_title), maxLines = 1) },
        text = { Text(stringResource(if (denied) R.string.ai_dictation_denied_message else R.string.ai_dictation_unavailable_message)) },
        confirmButton = {
            if (denied) {
                TextButton(onClick = {
                    onDismiss()
                    context.startActivity(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                }) { Text(stringResource(R.string.ai_dictation_open_settings), maxLines = 1) }
            } else {
                TextButton(onClick = onDismiss) { Text(stringResource(R.string.ai_dictation_close), maxLines = 1) }
            }
        },
        dismissButton = if (denied) ({ TextButton(onClick = onDismiss) { Text(stringResource(R.string.ai_dictation_close), maxLines = 1) } }) else null,
    )
}
