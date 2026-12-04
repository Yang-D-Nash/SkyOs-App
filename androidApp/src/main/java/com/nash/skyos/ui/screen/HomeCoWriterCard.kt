package com.nash.skyos.ui.screen

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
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
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.model.CoWriterHomeEntry
import com.nash.skyos.ui.theme.MysticDark
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/**
 * Home-Hero-Karte für den Songwriting-Co-Writer. Gleiche Sprache wie die Kapitel-Plakate (schwarzer Grund,
 * Verlauf, Display-Titel, Karten-Ecke 22), aber typografisch statt fotografisch: zwei Zeilen mit markiertem Reim
 * zeigen in einer Sekunde, worum es geht. Reine Präsentation; Zugang entscheidet [CoWriterHomeEntry].
 * iOS: `HomeCoWriterCard.swift`.
 */
internal object HomeCoWriterCardTokens {
    val height = 236.dp
    val titleSize = 36.sp
    const val verseOpacity = 0.34f
}

private val CoWriterTitleStyle = SkydownSectionTitleTextStyle.copy(fontSize = HomeCoWriterCardTokens.titleSize, lineHeight = 41.sp)

@Composable
internal fun HomeCoWriterCard(entry: CoWriterHomeEntry, onClick: () -> Unit, modifier: Modifier = Modifier) {
    val interaction = remember { MutableInteractionSource() }
    val shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius)
    val callToAction = stringResource(
        when (entry) {
            CoWriterHomeEntry.SignIn -> R.string.home_cowriter_cta_sign_in
            CoWriterHomeEntry.Unlock -> R.string.home_cowriter_cta_unlock
            else -> R.string.home_cowriter_cta_open
        },
    )
    Box(
        modifier
            .fillMaxWidth()
            .height(HomeCoWriterCardTokens.height)
            .skydownPressable(interaction)
            .clip(shape)
            .background(Color.Black)
            .border(BorderStroke(1.dp, Color.White.copy(alpha = 0.10f)), shape)
            .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = onClick)
            .testTag("home.cowriter"),
        contentAlignment = Alignment.BottomStart,
    ) {
        // Zwei eigene Beispielzeilen; nur der Reim leuchtet. Statisch, keine Schleife.
        val verse = buildAnnotatedString {
            append("Stadt aus Licht, ich halt den ")
            withStyle(SpanStyle(color = MysticDark)) { append("Takt") }
            append("\njede Zeile sitzt, jedes Wort ")
            withStyle(SpanStyle(color = MysticDark)) { append("exakt") }
        }
        Text(
            verse,
            style = SkydownBodyCaptionTextStyle.copy(fontSize = 15.sp, lineHeight = 21.sp, fontStyle = FontStyle.Italic),
            color = Color.White.copy(alpha = HomeCoWriterCardTokens.verseOpacity),
            textAlign = TextAlign.End,
            modifier = Modifier.align(Alignment.TopEnd).padding(18.dp).clearAndSetSemantics { },
        )
        Box(Modifier.fillMaxSize().background(Brush.verticalGradient(0.25f to Color.Transparent,
            1f to Color.Black.copy(alpha = 0.9f))))
        Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text(stringResource(R.string.home_cowriter_eyebrow), style = SkydownSectionEyebrowTextStyle,
                color = Color.White.copy(alpha = 0.7f))
            Text("Co-Writer", style = CoWriterTitleStyle, color = Color.White)
            Text(stringResource(R.string.home_cowriter_purpose), style = SkydownBodyCaptionTextStyle,
                color = Color.White.copy(alpha = 0.78f))
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp),
                modifier = Modifier.padding(top = 4.dp)) {
                Text(callToAction, style = SkydownBodyCaptionTextStyle.copy(fontSize = 15.sp, fontWeight = FontWeight.SemiBold),
                    color = Color.White.copy(alpha = 0.92f))
                Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null,
                    tint = Color.White.copy(alpha = 0.92f), modifier = Modifier.size(18.dp))
            }
        }
    }
}
