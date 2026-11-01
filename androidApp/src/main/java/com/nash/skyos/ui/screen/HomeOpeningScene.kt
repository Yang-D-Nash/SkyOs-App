package com.nash.skyos.ui.screen

import androidx.compose.foundation.Image
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.text.TextStyle
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownHeroSubtitleTextStyle
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

internal object HomeOpeningSceneTokens {
    const val photoHeight = 440f
    const val accessiblePhotoHeight = 320f
    const val sceneWidthScale = 1.12f
    const val readingInset = 56f
    const val accessibleReadingInset = 24f
    const val markWidth = 32f
    const val markHeight = 40f
    const val scenePadding = 24f
    const val brandSpacing = 12f
    const val contentSpacing = 12f
    const val headlineMinimum = 30f
    const val headlineMaximum = 48f
    const val headlineWidthScale = 0.115f
}
/** Full-width scene within Home's otherwise inset catalog; no negative padding or new IO. */
internal fun Modifier.homeCinemaBleed(): Modifier = layout { measurable, constraints ->
    if (!constraints.hasBoundedWidth) {
        val child = measurable.measure(constraints)
        layout(child.width, child.height) { child.placeRelative(0, 0) }
    } else {
        val inset = SkydownUiTokens.screenHorizontalPadding.roundToPx()
        val child = measurable.measure(constraints.copy(
            minWidth = constraints.minWidth + inset * 2, maxWidth = constraints.maxWidth + inset * 2))
        layout(constraints.maxWidth, child.height) { child.placeRelative(-inset, 0) }
    }
}

@Composable
internal fun HomeOpeningScene(
    eyebrow: String, title: String, subtitle: String, detail: String, imageUrl: String?,
    modifier: Modifier = Modifier, onOpenWork: (() -> Unit)? = null,
    actions: @Composable ColumnScope.() -> Unit,
) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val displayFont = remember { FontFamily(Font(R.font.syne_extrabold, FontWeight.ExtraBold)) }
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val posterAlpha by homeCinemaPosterAlpha(pressed)
    val workModifier = if (onOpenWork == null) Modifier else Modifier
        .clickable(interactionSource = interaction, indication = null,
            role = Role.Button, onClickLabel = stringResource(R.string.home_music_explore), onClick = onOpenWork)
        .testTag("home.work.open")
    Column(modifier.fillMaxWidth().background(MaterialTheme.colorScheme.background).testTag("home.opening.editorial")) {
        BoxWithConstraints(Modifier.fillMaxWidth().graphicsLayer { alpha = posterAlpha }.then(workModifier)) {
            val headline = (maxWidth.value * HomeOpeningSceneTokens.headlineWidthScale)
                .coerceIn(HomeOpeningSceneTokens.headlineMinimum, HomeOpeningSceneTokens.headlineMaximum)
            HomeCinemaBackdrop(imageUrl, Modifier.matchParentSize(), pressed = pressed)
            val sceneHeight = if (largeText) HomeOpeningSceneTokens.accessiblePhotoHeight
                else (maxWidth.value * HomeOpeningSceneTokens.sceneWidthScale)
                    .coerceIn(HomeOpeningSceneTokens.accessiblePhotoHeight, HomeOpeningSceneTokens.photoHeight)
            Column(Modifier.fillMaxWidth().heightIn(min = sceneHeight.dp)
                .padding(HomeOpeningSceneTokens.scenePadding.dp),
                verticalArrangement = Arrangement.spacedBy(0.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(HomeOpeningSceneTokens.brandSpacing.dp),
                    verticalAlignment = Alignment.CenterVertically) {
                    Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                        modifier = Modifier.size(HomeOpeningSceneTokens.markWidth.dp, HomeOpeningSceneTokens.markHeight.dp))
                    Text("22kydwn", fontFamily = displayFont, fontWeight = FontWeight.ExtraBold,
                        fontSize = 24.sp, color = Color.White)
                }
                Spacer(Modifier.weight(1f).heightIn(min = (if (largeText)
                    HomeOpeningSceneTokens.accessibleReadingInset else HomeOpeningSceneTokens.readingInset).dp))
                Column(verticalArrangement = Arrangement.spacedBy(HomeOpeningSceneTokens.contentSpacing.dp)) {
                    Text(eyebrow, style = SkydownHeroEyebrowTextStyle, color = Color.White)
                    Text(title, fontFamily = displayFont, fontWeight = FontWeight.ExtraBold,
                        fontSize = headline.sp, lineHeight = (headline * 1.05f).sp,
                        letterSpacing = (-headline * 0.05f).sp, color = Color.White,
                        style = TextStyle(shadow = with(LocalDensity.current) {
                            Shadow(Color.Black.copy(alpha = 0.48f), Offset(0f, 2.dp.toPx()),
                                HomeCinemaFinishTokens.titleShadow.dp.toPx())
                        }),
                        modifier = Modifier.semantics { heading() })
                    Text(subtitle, style = SkydownHeroSubtitleTextStyle, color = Color.White)
                    if (detail.isNotBlank() && detail.normalizedHomeComparison() != subtitle.normalizedHomeComparison()) {
                        Text(detail, style = SkydownBodyCaptionTextStyle, color = Color.White)
                    }
                }
            }
            Box(Modifier.fillMaxWidth().height(HomeCinemaFinishTokens.bridgeHeight.dp).align(Alignment.BottomCenter)
                .background(Brush.verticalGradient(listOf(Color.Transparent, MaterialTheme.colorScheme.background))))
        }
        Column(Modifier.fillMaxWidth().padding(horizontal = HomeOpeningSceneTokens.scenePadding.dp)
            .padding(bottom = HomeOpeningSceneTokens.scenePadding.dp), content = actions)
    }
}

private fun String.normalizedHomeComparison(): String = lowercase().replace(Regex("[^\\p{L}\\p{N}]+"), " ").trim()
