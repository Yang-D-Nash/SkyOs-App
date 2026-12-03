package com.nash.skyos.ui.screen

import androidx.annotation.DrawableRes
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle
import kotlin.math.abs

/**
 * Home-Kapitel: Film, Pieces und Studio als fotografische Plakate statt Icon-Zeilen (wie iOS `HomeChapterRail`).
 * Wischbar mit Einrasten, leichtes Parallax im Bild, Karten neben der Mitte treten zurück.
 */
internal object HomeChapterTokens {
    const val widthFraction = 0.72f
    val height = 340.dp
    val spacing = 14.dp
    val titleSize = 36.sp
    const val parallax = 0.12f
    const val imageOverscan = 1.18f
    const val restingScale = 0.94f
    const val restingOpacity = 0.72f
}

internal data class HomeChapter(val id: String, val title: String, val detail: String,
    @DrawableRes val image: Int, val action: () -> Unit)

private val ChapterTitleStyle = TextStyle(
    fontFamily = FontFamily(Font(R.font.sky_bodoni_display_bold, FontWeight.Bold)),
    fontWeight = FontWeight.Bold, fontSize = HomeChapterTokens.titleSize, lineHeight = 38.sp,
)

@Composable
internal fun HomeChapterRail(chapters: List<HomeChapter>, modifier: Modifier = Modifier) {
    val reduceMotion = rememberSkydownReduceMotion()
    val state = rememberLazyListState()
    BoxWithConstraints(modifier.fillMaxWidth().testTag("home.destinations")) {
        val cardWidth = maxWidth * HomeChapterTokens.widthFraction
        val cardWidthPx = with(LocalDensity.current) { cardWidth.toPx() }
        LazyRow(
            state = state,
            flingBehavior = rememberSnapFlingBehavior(state),
            horizontalArrangement = Arrangement.spacedBy(HomeChapterTokens.spacing),
            contentPadding = PaddingValues(end = maxWidth - cardWidth),
        ) {
            itemsIndexed(chapters, key = { _, chapter -> chapter.id }) { index, chapter ->
                Box(Modifier.width(cardWidth).graphicsLayer {
                    // Abstand der Karte zur Einrastposition, 0 = vorne; nur in der Zeichenebene gelesen.
                    val info = state.layoutInfo.visibleItemsInfo.firstOrNull { it.index == index }
                    val distance = info?.let { (abs(it.offset.toFloat()) / cardWidthPx).coerceIn(0f, 1f) } ?: 1f
                    val scale = if (reduceMotion) 1f else 1f - (1f - HomeChapterTokens.restingScale) * distance
                    scaleX = scale
                    scaleY = scale
                    alpha = 1f - (1f - HomeChapterTokens.restingOpacity) * distance
                }) {
                    HomeChapterCard(index + 1, chapter, cardWidthPx, reduceMotion) {
                        state.layoutInfo.visibleItemsInfo.firstOrNull { it.index == index }?.offset?.toFloat() ?: 0f
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeChapterCard(number: Int, chapter: HomeChapter, cardWidthPx: Float, reduceMotion: Boolean,
    offset: () -> Float) {
    val interaction = remember { MutableInteractionSource() }
    val shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius)
    Box(
        Modifier
            .fillMaxWidth()
            .height(HomeChapterTokens.height)
            .skydownPressable(interaction)
            .clip(shape)
            .background(Color.Black)
            .border(BorderStroke(1.dp, Color.White.copy(alpha = 0.10f)), shape)
            .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = chapter.action)
            .testTag("home.destination.${chapter.id}"),
        contentAlignment = Alignment.BottomStart,
    ) {
        Image(
            painter = painterResource(chapter.image), contentDescription = null, contentScale = ContentScale.Crop,
            modifier = Modifier.fillMaxSize().graphicsLayer {
                scaleX = HomeChapterTokens.imageOverscan
                scaleY = HomeChapterTokens.imageOverscan
                // Parallax: das Bild wandert langsamer als die Karte.
                translationX = if (reduceMotion) 0f else -offset() * HomeChapterTokens.parallax
            },
        )
        Box(Modifier.fillMaxSize().background(Brush.verticalGradient(0.35f to Color.Transparent,
            1f to Color.Black.copy(alpha = 0.88f))))
        Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text("%02d".format(number), style = SkydownSectionEyebrowTextStyle, color = Color.White.copy(alpha = 0.7f))
            Text(chapter.title, style = ChapterTitleStyle, color = Color.White)
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(chapter.detail, style = SkydownBodyCaptionTextStyle, color = Color.White.copy(alpha = 0.78f),
                    modifier = Modifier.weight(1f))
                Spacer(Modifier.width(8.dp))
                Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null,
                    tint = Color.White.copy(alpha = 0.85f))
            }
        }
    }
}
