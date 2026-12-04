package com.nash.skyos.ui.component

import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.PlainTooltip
import androidx.compose.material3.Text
import androidx.compose.material3.TooltipAnchorPosition
import androidx.compose.material3.TooltipBox
import androidx.compose.material3.TooltipDefaults
import androidx.compose.material3.rememberTooltipState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.Dp

/**
 * Labels in Kacheln und Reitern brechen nie mitten im Wort um (Owner 04.12.): Passt eines nicht in
 * eine Zeile, zeigt die ganze Reihe nur Symbole. Der Name bleibt per Gedrückthalten (Tooltip) und
 * für Screenreader erreichbar. Größere Schrift (fontScale ≥ 1.3) behält Text – dort ordnen die
 * Aufrufer die Reihe ohnehin untereinander an.
 */
@Composable
fun rememberLabelsFitOneLine(labels: List<String>, style: TextStyle, slotWidth: Dp, reserved: Dp): Boolean {
    val measurer = rememberTextMeasurer()
    val density = LocalDensity.current
    return remember(labels, style, slotWidth, reserved, density) {
        if (slotWidth == Dp.Infinity) return@remember true
        val available = with(density) { (slotWidth - reserved).roundToPx() }
        available > 0 && labels.all { label ->
            measurer.measure(label, style, maxLines = 1, softWrap = false).size.width <= available
        }
    }
}

/** Zeigt [label] beim Gedrückthalten über einem Symbol-Bedienelement. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SkydownIconLabelTooltip(label: String, content: @Composable () -> Unit) {
    TooltipBox(
        positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
        tooltip = { PlainTooltip { Text(label) } },
        state = rememberTooltipState(),
        content = content,
    )
}
