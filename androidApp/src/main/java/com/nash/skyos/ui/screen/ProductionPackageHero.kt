package com.nash.skyos.ui.screen

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontFamily
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.skydownSecondaryText

@Composable
internal fun ProductionPackageHero() {
    val secondary = MaterialTheme.colorScheme.skydownSecondaryText()
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Image(
            painter = painterResource(R.drawable.skydown_live_production),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = Modifier.fillMaxWidth().aspectRatio(2.4f)
                .clip(RoundedCornerShape(SkydownUiTokens.heroCornerRadius)),
        )
        Text("SKYDOWN · PRODUKTION", style = MaterialTheme.typography.labelMedium, color = secondary)
        Text("Filmproduktion", style = MaterialTheme.typography.headlineLarge, fontFamily = FontFamily.Serif,
            modifier = Modifier.semantics { heading() })
        Text("Wir filmen vor Ort oder arbeiten mit deinem Material.", color = secondary)
    }
}
