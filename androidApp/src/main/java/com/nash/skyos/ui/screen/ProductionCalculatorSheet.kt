package com.nash.skyos.ui.screen

import com.nash.skyos.ui.component.rememberSkydownSheetState
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.animateIntAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Business
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Phone
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Sync
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.SheetValue
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.BrandPill
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownStandardEasing
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.model.ProductionCalculatorCatalog
import com.nash.skyos.ui.model.ProductionCalculatorStep
import com.nash.skyos.ui.model.ProductionCalculatorUiState
import com.nash.skyos.ui.model.ProductionContactReadiness
import com.nash.skyos.ui.component.ProductionContactHint
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.model.ProductionClientSegmentOption
import com.nash.skyos.ui.model.ProductionExtraOption
import com.nash.skyos.ui.model.ProductionProjectOption
import com.nash.skyos.ui.model.canAdvanceFromCurrentStep
import com.nash.skyos.ui.model.quoteLineItems
import com.nash.skyos.ui.model.selectedClientSegmentOption
import com.nash.skyos.ui.model.selectedDayRateEur
import com.nash.skyos.ui.model.selectedProjectOption
import com.nash.skyos.ui.model.totalPrice
import com.nash.skyos.ui.theme.SkydownCardTitleTextStyle
import com.nash.skyos.ui.theme.SkydownEditorialCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownHeroSubtitleTextStyle
import com.nash.skyos.ui.theme.SkydownHeroTitleTextStyle
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownError
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownSuccess
import com.nash.skyos.ui.theme.skydownText
import com.nash.skyos.ui.viewmodel.ProductionCalculatorViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProductionCalculatorSheet(
    onDismiss: () -> Unit,
    viewModel: ProductionCalculatorViewModel = viewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val reduceMotion = rememberSkydownReduceMotion()
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val endEditing = { focus.clearFocus(); keyboard?.hide(); Unit }
    val sheetState = rememberSkydownSheetState(
        confirmValueChange = { !uiState.isSubmitting || it != SheetValue.Hidden },
    )

    LaunchedEffect(uiState.feedbackMessage) {
        if (!uiState.feedbackMessage.isNullOrBlank() && !uiState.feedbackIsError) {
            kotlinx.coroutines.delay(3_200)
            viewModel.dismissFeedback()
        }
    }

    ModalBottomSheet(
        onDismissRequest = { if (!uiState.isSubmitting) { endEditing(); onDismiss() } },
        sheetState = sheetState,
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        tonalElevation = 0.dp,
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .fillMaxHeight(0.92f)
                .navigationBarsPadding()
                .imePadding()
                .padding(start = 20.dp, end = 20.dp, top = 6.dp, bottom = 18.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        ) {
            ProductionCalculatorHeader(
                uiState = uiState,
                accent = accent,
            )

            AnimatedContent(
                targetState = uiState.step,
                modifier = Modifier.weight(1f),
                transitionSpec = {
                    if (reduceMotion) {
                        fadeIn(animationSpec = snap()) togetherWith fadeOut(animationSpec = snap())
                    } else {
                        val direction = if (targetState.position > initialState.position) 1 else -1
                        (
                            fadeIn(
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.contentRevealEnterMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) + scaleIn(
                                initialScale = 0.985f,
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.contentRevealEnterMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) + slideInHorizontally(
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.contentRevealEnterMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) { width -> direction * width / 7 }
                            ) togetherWith (
                            fadeOut(
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.statusExitDurationMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) + scaleOut(
                                targetScale = 0.992f,
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.statusExitDurationMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) + slideOutHorizontally(
                                animationSpec = tween(
                                    durationMillis = SkydownMotionTokens.statusExitDurationMillis,
                                    easing = SkydownStandardEasing,
                                ),
                            ) { width -> -direction * width / 9 }
                            )
                    }
                },
                label = "production-calculator-step",
            ) { step ->
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                ) {
                    when (step) {
                        ProductionCalculatorStep.CLIENT -> ProductionClientSegmentStep(
                            uiState = uiState,
                            onSelectSegment = viewModel::selectSegment,
                        )
                        ProductionCalculatorStep.PROJECT -> ProductionProjectStep(
                            uiState = uiState,
                            onSelectProject = viewModel::selectProject,
                        )
                        ProductionCalculatorStep.SHOOT_DAYS -> ProductionShootDaysStep(
                            uiState = uiState,
                            onChangeShootDays = viewModel::changeShootDays,
                            onSetShootDays = viewModel::setShootDays,
                        )
                        ProductionCalculatorStep.EXTRAS -> ProductionExtrasStep(
                            uiState = uiState,
                            onToggleExtra = viewModel::toggleExtra,
                        )
                        ProductionCalculatorStep.RESULT -> ProductionResultStep(
                            uiState = uiState,
                            onUpdateName = viewModel::updateContactName,
                            onUpdateEmail = viewModel::updateContactEmail,
                            onUpdateCompany = viewModel::updateContactCompany,
                            onUpdatePhone = viewModel::updateContactPhone,
                            onUpdateMessage = viewModel::updateContactMessage,
                            onToggleConsent = viewModel::toggleAcceptsContact,
                        )
                    }

                    uiState.feedbackMessage?.let { message ->
                        ProductionFeedbackPanel(
                            message = message,
                            isError = uiState.feedbackIsError,
                        )
                    }
                }
            }

            ProductionCalculatorBottomBar(
                uiState = uiState,
                onBack = { endEditing(); viewModel.previousStep() },
                onNext = { endEditing(); viewModel.nextStep() },
                onSubmit = { endEditing(); viewModel.submitConsultation() },
                onDone = {
                    endEditing()
                    viewModel.resetAfterCompletion()
                    onDismiss()
                },
            )
        }
    }
}

@Composable
private fun ProductionCalculatorHeader(
    uiState: ProductionCalculatorUiState,
    accent: Color,
) {
    val progress by animateFloatAsState(
        targetValue = (uiState.step.position + 1).toFloat() / ProductionCalculatorStep.all.size.toFloat(),
        animationSpec = tween(
            durationMillis = SkydownMotionTokens.premiumAccentTransitionMillis,
            easing = SkydownStandardEasing,
        ),
        label = "production-calculator-progress",
    )

    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.Top,
        ) {
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                Text(
                    text = stringResource(R.string.production_calculator_sheet_eyebrow),
                    style = SkydownHeroEyebrowTextStyle,
                    color = accent,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                Text(
                    text = stringResource(R.string.production_calculator_sheet_title),
                    style = SkydownCardTitleTextStyle,
                    color = MaterialTheme.colorScheme.skydownText(),
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
                Text(
                    text = stringResource(R.string.production_calculator_sheet_subtitle),
                    style = SkydownEditorialCaptionTextStyle,
                    color = MaterialTheme.colorScheme.skydownSecondaryText(),
                )
            }
            ProductionStepCounter(
                step = uiState.step.position + 1,
                total = ProductionCalculatorStep.all.size,
                accent = accent,
            )
        }

        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(7.dp)
                .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                .background(MaterialTheme.colorScheme.skydownSecondaryBackground().copy(alpha = 0.72f)),
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth(progress)
                    .height(7.dp)
                    .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                    .background(
                        Brush.horizontalGradient(
                            listOf(
                                accent,
                                MaterialTheme.colorScheme.skydownAccentHighlight(),
                            ),
                        ),
                ),
            )
        }

        ProductionCalculatorSummaryStrip(
            uiState = uiState,
            accent = accent,
        )
    }
}

@Composable
private fun ProductionCalculatorSummaryStrip(
    uiState: ProductionCalculatorUiState,
    accent: Color,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState()),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        BrandPill(
            text = uiState.selectedClientSegmentOption()?.title
                ?: stringResource(R.string.production_calculator_summary_segment_pending),
            tint = MaterialTheme.colorScheme.skydownAccentMystic(),
        )
        BrandPill(
            text = uiState.selectedProjectOption()?.title
                ?: stringResource(R.string.production_calculator_summary_project_pending),
            tint = accent,
        )
        BrandPill(
            text = if (uiState.shootDays == 1) {
                stringResource(R.string.production_calculator_summary_day_single)
            } else {
                stringResource(R.string.production_calculator_summary_days, uiState.shootDays)
            },
            tint = MaterialTheme.colorScheme.skydownAccent(),
        )
        BrandPill(
            text = if (uiState.selectedExtraIds.isEmpty()) {
                stringResource(R.string.production_calculator_summary_extras_none)
            } else {
                stringResource(R.string.production_calculator_summary_extras_count, uiState.selectedExtraIds.size)
            },
            tint = MaterialTheme.colorScheme.skydownAccentHighlight(),
        )
    }
}

@Composable
private fun ProductionStepCounter(
    step: Int,
    total: Int,
    accent: Color,
) {
    Box(
        modifier = Modifier
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(accent.copy(alpha = 0.13f))
            .border(1.dp, accent.copy(alpha = 0.24f), RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .padding(horizontal = 12.dp, vertical = 8.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = stringResource(R.string.production_calculator_progress_count, step, total),
            style = MaterialTheme.typography.labelMedium,
            fontWeight = FontWeight.Bold,
            color = accent,
        )
    }
}

@Composable
private fun ProductionClientSegmentStep(
    uiState: ProductionCalculatorUiState,
    onSelectSegment: (String) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.skydownAccentHighlight()
    ProductionQuestionHeader(
        label = stringResource(R.string.production_calculator_step_client_label),
        title = stringResource(R.string.production_calculator_client_question),
        subtitle = stringResource(R.string.production_calculator_client_subtitle),
        accent = accent,
    )
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        ProductionCalculatorCatalog.clientSegmentOptions.forEach { option ->
            ProductionClientSegmentOptionRow(
                option = option,
                selected = option.id == uiState.selectedSegmentId,
                onClick = {
                    haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                    onSelectSegment(option.id)
                },
            )
        }
    }
}

@Composable
private fun ProductionProjectStep(
    uiState: ProductionCalculatorUiState,
    onSelectProject: (String) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    ProductionQuestionHeader(
        label = stringResource(R.string.production_calculator_step_project_label),
        title = stringResource(R.string.production_calculator_project_question),
        subtitle = stringResource(R.string.production_calculator_project_subtitle),
        accent = accent,
    )
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        uiState.selectedClientSegmentOption()?.let { segment ->
            ProductionScopeInsightCard(
                title = stringResource(R.string.production_calculator_scope_active, segment.title),
                body = stringResource(R.string.production_calculator_scope_body),
                accent = accent,
            )
        }

        val projectOptions = uiState.selectedSegmentId?.let(ProductionCalculatorCatalog::projectOptionsForSegment)
            ?: ProductionCalculatorCatalog.projectOptions
        projectOptions.forEach { option ->
            ProductionProjectOptionRow(
                option = option,
                selected = option.id == uiState.selectedProjectId,
                onClick = {
                    haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                    onSelectProject(option.id)
                },
            )
        }
    }
}

@Composable
private fun ProductionShootDaysStep(
    uiState: ProductionCalculatorUiState,
    onChangeShootDays: (Int) -> Unit,
    onSetShootDays: (Int) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.skydownAccent()
    val dayRate = uiState.selectedDayRateEur()
    val shootDaysPrice = uiState.shootDays * dayRate

    ProductionQuestionHeader(
        label = stringResource(R.string.production_calculator_step_days_label),
        title = stringResource(R.string.production_calculator_days_question),
        subtitle = stringResource(R.string.production_calculator_days_subtitle),
        accent = accent,
    )

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(
                Brush.linearGradient(
                    listOf(
                        MaterialTheme.colorScheme.skydownCardBackground(),
                        accent.copy(alpha = 0.09f),
                        MaterialTheme.colorScheme.skydownSecondaryBackground().copy(alpha = 0.42f),
                    ),
                ),
            )
            .border(1.dp, MaterialTheme.colorScheme.onSurface.copy(alpha = 0.09f), RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .padding(18.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
    ) {
        Text(
            text = uiState.shootDays.toString(),
            style = SkydownHeroTitleTextStyle,
            color = MaterialTheme.colorScheme.skydownText(),
            maxLines = 1,
        )
        Text(
            text = if (uiState.shootDays == 1) {
                stringResource(R.string.production_calculator_day_singular)
            } else {
                stringResource(R.string.production_calculator_day_plural)
            },
            style = SkydownHeroSubtitleTextStyle,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            SkydownPremiumIconAction(
                icon = Icons.Default.Remove,
                contentDescription = stringResource(R.string.production_calculator_decrease_days),
                onClick = {
                    onChangeShootDays(-1)
                },
                accent = accent,
                enabled = uiState.shootDays > ProductionCalculatorCatalog.minShootDays,
                size = 52.dp,
                iconSize = 23.dp,
            )
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text(
                    text = stringResource(
                        R.string.production_calculator_days_formula,
                        uiState.shootDays,
                        formatEuro(dayRate),
                    ),
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.skydownText(),
                )
                Text(
                    text = formatEuro(shootDaysPrice),
                    style = MaterialTheme.typography.bodyMedium,
                    color = accent,
                    fontWeight = FontWeight.Bold,
                )
            }
            SkydownPremiumIconAction(
                icon = Icons.Default.Add,
                contentDescription = stringResource(R.string.production_calculator_increase_days),
                onClick = {
                    onChangeShootDays(1)
                },
                accent = accent,
                enabled = uiState.shootDays < ProductionCalculatorCatalog.maxShootDays,
                size = 52.dp,
                iconSize = 23.dp,
            )
        }

        Row(
            modifier = Modifier.horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            listOf(1, 2, 3, 5).forEach { day ->
                BrandPill(
                    text = stringResource(R.string.production_calculator_days_preset, day),
                    tint = if (day == uiState.shootDays) accent else MaterialTheme.colorScheme.skydownSecondaryText(),
                    onClick = {
                        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                        onSetShootDays(day)
                    },
                )
            }
        }
    }
}

@Composable
private fun ProductionExtrasStep(
    uiState: ProductionCalculatorUiState,
    onToggleExtra: (String) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.skydownAccentHighlight()
    ProductionQuestionHeader(
        label = stringResource(R.string.production_calculator_step_extras_label),
        title = stringResource(R.string.production_calculator_extras_question),
        subtitle = stringResource(R.string.production_calculator_extras_subtitle),
        accent = accent,
    )

    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        ProductionCalculatorCatalog.extraOptions.forEach { extra ->
            ProductionExtraOptionRow(
                option = extra,
                selected = extra.id in uiState.selectedExtraIds,
                onClick = {
                    haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                    onToggleExtra(extra.id)
                },
            )
        }
    }

    ProductionLiveTotalBar(
        label = if (uiState.selectedExtraIds.isEmpty()) {
            stringResource(R.string.production_calculator_extras_none)
        } else {
            stringResource(R.string.production_calculator_extras_selected, uiState.selectedExtraIds.size)
        },
        total = uiState.totalPrice(),
        accent = accent,
    )
}

@Composable
private fun ProductionResultStep(
    uiState: ProductionCalculatorUiState,
    onUpdateName: (String) -> Unit,
    onUpdateEmail: (String) -> Unit,
    onUpdateCompany: (String) -> Unit,
    onUpdatePhone: (String) -> Unit,
    onUpdateMessage: (String) -> Unit,
    onToggleConsent: () -> Unit,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    val isPrivateScope = uiState.selectedSegmentId == "private"
    val animatedTotal by animateIntAsState(
        targetValue = uiState.totalPrice(),
        animationSpec = tween(
            durationMillis = SkydownMotionTokens.priceCountMillis,
            easing = SkydownStandardEasing,
        ),
        label = "production-calculator-total",
    )

    ProductionQuestionHeader(
        label = stringResource(R.string.production_calculator_step_result_label),
        title = stringResource(R.string.production_calculator_result_title),
        subtitle = stringResource(R.string.production_calculator_result_subtitle),
        accent = accent,
    )

    if (!uiState.submittedRequestId.isNullOrBlank()) {
        ProductionSuccessPanel(requestId = uiState.submittedRequestId)
    }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(
                Brush.linearGradient(
                    listOf(
                        accent.copy(alpha = 0.18f),
                        MaterialTheme.colorScheme.skydownCardBackground(),
                        MaterialTheme.colorScheme.skydownAccentHighlight().copy(alpha = 0.11f),
                    ),
                ),
            )
            .border(1.dp, accent.copy(alpha = 0.24f), RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .padding(18.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
    ) {
        Text(
            text = stringResource(R.string.production_calculator_total_label),
            style = SkydownHeroEyebrowTextStyle,
            color = accent,
        )
        Text(
            text = formatEuro(animatedTotal),
            style = SkydownHeroTitleTextStyle,
            color = MaterialTheme.colorScheme.skydownText(),
            maxLines = 1,
        )
        Text(
            text = stringResource(R.string.production_calculator_total_note),
            style = SkydownEditorialCaptionTextStyle,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
        )
    }

    ProductionBudgetComfortCard()

    ProductionBreakdownCard(uiState = uiState)

    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        SkydownWorkspaceHeader(
            section = "STUDIO / PROJEKT",
            title = stringResource(R.string.production_calculator_contact_title),
            message = stringResource(R.string.production_calculator_contact_subtitle),
            world = SkydownAtmosphereWorld.Music,
        )
        SkydownPremiumTextField(
            value = uiState.contactName,
            enabled = !uiState.isSubmitting,
            onValueChange = onUpdateName,
            label = stringResource(R.string.production_contact_name_required),
            leadingIcon = Icons.Default.Person,
            keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
                imeAction = ImeAction.Next,
            ),
        )
        SkydownPremiumTextField(
            value = uiState.contactEmail,
            enabled = !uiState.isSubmitting,
            onValueChange = onUpdateEmail,
            label = stringResource(R.string.production_contact_email_required),
            isError = uiState.contactEmail.isNotBlank() && !ProductionContactReadiness.isEmailValid(uiState.contactEmail),
            supportingText = if (uiState.contactEmail.isNotBlank() && !ProductionContactReadiness.isEmailValid(uiState.contactEmail))
                stringResource(R.string.production_contact_need_email) else null,
            leadingIcon = Icons.Default.Email,
            keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
                keyboardType = KeyboardType.Email,
                imeAction = ImeAction.Next,
            ),
        )
        SkydownPremiumTextField(
            value = uiState.contactCompany,
            enabled = !uiState.isSubmitting,
            onValueChange = onUpdateCompany,
            label = if (isPrivateScope) {
                stringResource(R.string.production_calculator_field_private_context)
            } else {
                stringResource(R.string.production_calculator_field_company)
            },
            leadingIcon = if (isPrivateScope) Icons.Default.Person else Icons.Default.Business,
            keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
                imeAction = ImeAction.Next,
            ),
        )
        SkydownPremiumTextField(
            value = uiState.contactPhone,
            enabled = !uiState.isSubmitting,
            onValueChange = onUpdatePhone,
            label = stringResource(R.string.production_calculator_field_phone),
            leadingIcon = Icons.Default.Phone,
            keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
                keyboardType = KeyboardType.Phone,
                imeAction = ImeAction.Next,
            ),
        )
        SkydownPremiumTextField(
            value = uiState.contactMessage,
            enabled = !uiState.isSubmitting,
            onValueChange = onUpdateMessage,
            label = if (isPrivateScope) {
                stringResource(R.string.production_calculator_field_private_message)
            } else {
                stringResource(R.string.production_calculator_field_message)
            },
            leadingIcon = Icons.Default.Movie,
            singleLine = false,
            minLines = 3,
            maxLines = 5,
            keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
                imeAction = ImeAction.Default,
            ),
        )
        ProductionConsentRow(
            accepted = uiState.acceptsContact,
            enabled = !uiState.isSubmitting,
            onToggle = onToggleConsent,
        )
        if (uiState.submittedRequestId.isNullOrBlank() && !uiState.isSubmitting) {
            ProductionContactHint(ProductionContactReadiness.evaluate(uiState.contactName, uiState.contactEmail, uiState.acceptsContact))
        }
    }
}

@Composable
private fun ProductionQuestionHeader(
    label: String,
    title: String,
    subtitle: String,
    accent: Color,
) {
    Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Text(
            text = label,
            style = SkydownHeroEyebrowTextStyle,
            color = accent,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            text = title,
            style = SkydownCardTitleTextStyle,
            color = MaterialTheme.colorScheme.skydownText(),
        )
        Text(
            text = subtitle,
            style = SkydownEditorialCaptionTextStyle,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
        )
    }
}

@Composable
private fun ProductionClientSegmentOptionRow(
    option: ProductionClientSegmentOption,
    selected: Boolean,
    onClick: () -> Unit,
) {
    val startingPrice = ProductionCalculatorCatalog.projectOptionsForSegment(option.id)
        .minOfOrNull { project -> project.basePrice + option.dayRateEur }
        ?: option.dayRateEur
    ProductionSelectableRow(
        title = option.title,
        subtitle = "${option.subtitle} ${option.detail}",
        trailing = "ab ${formatEuro(startingPrice)}",
        selected = selected,
        accent = MaterialTheme.colorScheme.skydownAccentHighlight(),
        icon = if (option.id == "business") Icons.Default.Business else Icons.Default.Person,
        onClick = onClick,
    )
}

@Composable
private fun ProductionProjectOptionRow(
    option: ProductionProjectOption,
    selected: Boolean,
    onClick: () -> Unit,
) {
    ProductionSelectableRow(
        title = option.title,
        subtitle = option.subtitle,
        trailing = formatEuro(option.basePrice),
        selected = selected,
        accent = MaterialTheme.colorScheme.skydownAccentMystic(),
        icon = Icons.Default.Movie,
        onClick = onClick,
    )
}

@Composable
private fun ProductionExtraOptionRow(
    option: ProductionExtraOption,
    selected: Boolean,
    onClick: () -> Unit,
) {
    ProductionSelectableRow(
        title = option.title,
        subtitle = option.subtitle,
        trailing = "+${formatEuro(option.price)}",
        selected = selected,
        accent = MaterialTheme.colorScheme.skydownAccentHighlight(),
        icon = Icons.Default.CheckCircle,
        onClick = onClick,
    )
}

@Composable
private fun ProductionScopeInsightCard(
    title: String,
    body: String,
    accent: Color,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(accent.copy(alpha = 0.09f))
            .border(1.dp, MaterialTheme.colorScheme.onSurface.copy(alpha = 0.09f), RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .padding(14.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(
            imageVector = Icons.Default.CheckCircle,
            contentDescription = null,
            tint = accent,
            modifier = Modifier.size(22.dp),
        )
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(3.dp),
        ) {
            Text(
                text = title,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.skydownText(),
            )
            Text(
                text = body,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.skydownSecondaryText(),
            )
        }
    }
}

@Composable
private fun ProductionSelectableRow(
    title: String,
    subtitle: String,
    trailing: String,
    selected: Boolean,
    accent: Color,
    icon: ImageVector,
    onClick: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val interactionSource = remember { MutableInteractionSource() }
    val selectedScale by animateFloatAsState(
        targetValue = if (selected) 1.006f else 1f,
        animationSpec = skydownTween(SkydownMotionTokens.microInteractionMillis),
        label = "production-row-selected-scale",
    )
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .graphicsLayer {
                scaleX = selectedScale
                scaleY = selectedScale
            }
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(
                Brush.linearGradient(
                    listOf(
                        colorScheme.skydownCardBackground(),
                        accent.copy(alpha = if (selected) 0.16f else 0.055f),
                        colorScheme.skydownSecondaryBackground().copy(alpha = 0.36f),
                    ),
                ),
            )
            .border(
                width = 1.dp,
                color = accent.copy(alpha = if (selected) 0.48f else 0.14f),
                shape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius),
            )
            .skydownPressable(interactionSource = interactionSource, pressedScale = 0.986f)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .padding(horizontal = 14.dp, vertical = 14.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(42.dp)
                .clip(CircleShape)
                .background(accent.copy(alpha = if (selected) 0.18f else 0.10f)),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                imageVector = if (selected) Icons.Default.CheckCircle else icon,
                contentDescription = null,
                tint = accent,
                modifier = Modifier.size(21.dp),
            )
        }
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(4.dp),
        ) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = colorScheme.skydownText(),
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = colorScheme.skydownSecondaryText(),
            )
        }
        Text(
            text = trailing,
            style = MaterialTheme.typography.labelLarge,
            fontWeight = FontWeight.Bold,
            color = accent,
        )
    }
}

@Composable
private fun ProductionBudgetComfortCard() {
    val accent = MaterialTheme.colorScheme.skydownAccentHighlight()
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(accent.copy(alpha = 0.085f))
            .border(1.dp, MaterialTheme.colorScheme.onSurface.copy(alpha = 0.09f), RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            verticalAlignment = Alignment.Top,
        ) {
            Icon(
                imageVector = Icons.Default.Sync,
                contentDescription = null,
                tint = accent,
                modifier = Modifier.size(22.dp),
            )
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(3.dp),
            ) {
                Text(
                    text = stringResource(R.string.production_calculator_comfort_title),
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.skydownText(),
                )
                Text(
                    text = stringResource(R.string.production_calculator_comfort_body),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.skydownSecondaryText(),
                )
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            listOf(
                R.string.production_calculator_comfort_item_guide,
                R.string.production_calculator_comfort_item_briefing,
                R.string.production_calculator_comfort_item_scope,
            ).forEach { label ->
                Text(
                    text = stringResource(label),
                    modifier = Modifier
                        .weight(1f)
                        .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
                        .background(MaterialTheme.colorScheme.skydownSecondaryBackground().copy(alpha = 0.48f))
                        .padding(horizontal = 9.dp, vertical = 9.dp),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.skydownText(),
                )
            }
        }
    }
}

@Composable
private fun ProductionLiveTotalBar(
    label: String,
    total: Int,
    accent: Color,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(accent.copy(alpha = 0.11f))
            .border(1.dp, accent.copy(alpha = 0.22f), RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .padding(horizontal = 16.dp, vertical = 13.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
            modifier = Modifier.weight(1f),
        )
        Text(
            text = formatEuro(total),
            style = MaterialTheme.typography.titleMedium,
            color = accent,
            fontWeight = FontWeight.Bold,
        )
    }
}

@Composable
private fun ProductionBreakdownCard(uiState: ProductionCalculatorUiState) {
    val accent = MaterialTheme.colorScheme.skydownAccent()
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(MaterialTheme.colorScheme.skydownCardBackground())
            .border(1.dp, MaterialTheme.colorScheme.onSurface.copy(alpha = 0.09f), RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
    ) {
        Text(
            text = stringResource(R.string.production_calculator_breakdown_title),
            style = SkydownCardTitleTextStyle,
            color = MaterialTheme.colorScheme.skydownText(),
        )
        uiState.quoteLineItems().forEach { line ->
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                verticalAlignment = Alignment.Top,
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = line.title,
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.skydownText(),
                    )
                    Text(
                        text = line.detail,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.skydownSecondaryText(),
                    )
                }
                Text(
                    text = formatEuro(line.amount),
                    style = MaterialTheme.typography.bodyMedium,
                    color = accent,
                    fontWeight = FontWeight.Bold,
                )
            }
        }
    }
}

@Composable
private fun ProductionConsentRow(
    accepted: Boolean,
    enabled: Boolean,
    onToggle: () -> Unit,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    val interactionSource = remember { MutableInteractionSource() }
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(accent.copy(alpha = 0.08f))
            .border(1.dp, MaterialTheme.colorScheme.onSurface.copy(alpha = 0.09f), RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .skydownPressable(interactionSource = interactionSource, pressedScale = 0.988f)
            .clickable(
                enabled = enabled,
                interactionSource = interactionSource,
                indication = null,
                onClick = onToggle,
            )
            .padding(14.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.Top,
    ) {
        Box(
            modifier = Modifier
                .size(30.dp)
                .clip(CircleShape)
                .background(if (accepted) accent else MaterialTheme.colorScheme.skydownCardBackground())
                .border(1.dp, accent.copy(alpha = 0.34f), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            if (accepted) {
                Icon(
                    imageVector = Icons.Default.CheckCircle,
                    contentDescription = null,
                    tint = Color.White,
                    modifier = Modifier.size(18.dp),
                )
            }
        }
        Text(
            text = stringResource(R.string.production_calculator_consent),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
            modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun ProductionFeedbackPanel(
    message: String,
    isError: Boolean,
) {
    val color = if (isError) MaterialTheme.colorScheme.skydownError() else MaterialTheme.colorScheme.skydownSuccess()
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(color.copy(alpha = 0.10f))
            .border(1.dp, color.copy(alpha = 0.24f), RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .padding(13.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(
            imageVector = if (isError) Icons.Default.Sync else Icons.Default.CheckCircle,
            contentDescription = null,
            tint = color,
            modifier = Modifier.size(20.dp),
        )
        Text(
            text = message,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.skydownText(),
            modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun ProductionSuccessPanel(requestId: String) {
    val color = MaterialTheme.colorScheme.skydownSuccess()
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(color.copy(alpha = 0.10f))
            .border(1.dp, color.copy(alpha = 0.24f), RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        Text(
            text = stringResource(R.string.production_calculator_success_title),
            style = SkydownCardTitleTextStyle,
            color = color,
        )
        Text(
            text = stringResource(R.string.production_calculator_success_body, requestId),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.skydownSecondaryText(),
        )
    }
}

@Composable
private fun ProductionCalculatorBottomBar(
    uiState: ProductionCalculatorUiState,
    onBack: () -> Unit,
    onNext: () -> Unit,
    onSubmit: () -> Unit,
    onDone: () -> Unit,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    val isSubmitted = !uiState.submittedRequestId.isNullOrBlank()
    val contactReadiness = ProductionContactReadiness.evaluate(uiState.contactName, uiState.contactEmail, uiState.acceptsContact)
    val budgetText = if (uiState.selectedProjectId == null) {
        stringResource(R.string.production_calculator_budget_from)
    } else {
        formatEuro(uiState.totalPrice())
    }
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius)),
        color = MaterialTheme.colorScheme.skydownCardBackground().copy(alpha = 0.96f),
        tonalElevation = 0.dp,
        shadowElevation = 0.dp,
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                    .background(accent.copy(alpha = 0.095f))
                    .border(
                        1.dp,
                        accent.copy(alpha = 0.18f),
                        RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                    )
                    .padding(horizontal = 14.dp, vertical = 10.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = stringResource(R.string.production_calculator_live_budget),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.skydownSecondaryText(),
                    fontWeight = FontWeight.Bold,
                )
                Text(
                    text = budgetText,
                    style = MaterialTheme.typography.titleMedium,
                    color = accent,
                    fontWeight = FontWeight.Bold,
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                if (uiState.step.position > 0 && !isSubmitted) {
                    BrandActionButton(
                        text = stringResource(R.string.production_calculator_back),
                        enabled = !uiState.isSubmitting,
                        onClick = onBack,
                        accent = accent,
                        filled = false,
                        icon = Icons.AutoMirrored.Filled.ArrowBack,
                        modifier = Modifier.weight(0.78f),
                    )
                }

                val actionText = when {
                    isSubmitted -> stringResource(R.string.production_calculator_done)
                    uiState.step == ProductionCalculatorStep.RESULT -> stringResource(R.string.production_calculator_submit)
                    else -> stringResource(R.string.production_calculator_next)
                }
                BrandActionButton(
                    text = actionText,
                    onClick = when {
                        isSubmitted -> onDone
                        uiState.step == ProductionCalculatorStep.RESULT -> onSubmit
                        else -> onNext
                    },
                    enabled = !uiState.isSubmitting && (isSubmitted || if (uiState.step == ProductionCalculatorStep.RESULT)
                        contactReadiness == ProductionContactReadiness.Ready else uiState.canAdvanceFromCurrentStep()),
                    isLoading = uiState.isSubmitting,
                    accent = accent,
                    icon = if (isSubmitted) Icons.Default.CheckCircle else Icons.AutoMirrored.Filled.ArrowForward,
                    modifier = Modifier.weight(1.2f),
                )
            }
        }
    }
}

private fun formatEuro(amount: Int): String = "%,d EUR".format(java.util.Locale.GERMANY, amount)
