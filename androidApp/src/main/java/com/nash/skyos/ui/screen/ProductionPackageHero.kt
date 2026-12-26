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
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.model.ProductionPackageCopy
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.skydownSecondaryText

@Composable
internal fun ProductionPackageHero(copy: ProductionPackageCopy) {
    val secondary = MaterialTheme.colorScheme.skydownSecondaryText()
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Image(
            painter = painterResource(R.drawable.skydown_live_production),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = Modifier.fillMaxWidth().aspectRatio(2.4f)
                .clip(RoundedCornerShape(SkydownUiTokens.heroCornerRadius)),
        )
        Text(copy["heroKicker"],
            style = MaterialTheme.typography.labelMedium, letterSpacing = 1.2.sp, color = secondary)
        Text(copy["heroTitle"], style = SkydownCinemaEditorialTextStyle,
            modifier = Modifier.semantics { heading() })
        Text(copy["heroBody"], color = secondary)
    }
}
