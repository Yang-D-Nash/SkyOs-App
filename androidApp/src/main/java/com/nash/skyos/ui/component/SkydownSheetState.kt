package com.nash.skyos.ui.component

import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.SheetState
import androidx.compose.material3.SheetValue
import androidx.compose.material3.rememberBottomSheetState
import androidx.compose.runtime.Composable

/**
 * Ein Sheet-Zustand für alle SKYDOWN-Sheets (iOS: `.skydownSheet(.form | .browse)`).
 * Material 3 1.5 ersetzt `rememberModalBottomSheetState` durch `rememberBottomSheetState` – gleiche Semantik:
 * `skipPartiallyExpanded = true` → nur „zu“ und „ganz offen“ (Formular), sonst auch halb offen (Stöbern).
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun rememberSkydownSheetState(
    skipPartiallyExpanded: Boolean = false,
    confirmValueChange: (SheetValue) -> Boolean = { true },
): SheetState = rememberBottomSheetState(
    initialValue = SheetValue.Hidden,
    enabledValues = if (skipPartiallyExpanded) {
        setOf(SheetValue.Hidden, SheetValue.Expanded)
    } else {
        setOf(SheetValue.Hidden, SheetValue.PartiallyExpanded, SheetValue.Expanded)
    },
    confirmValueChange = confirmValueChange,
)
