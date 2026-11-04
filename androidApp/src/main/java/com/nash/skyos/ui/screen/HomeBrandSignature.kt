package com.nash.skyos.ui.screen

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownLottieAccent
import com.nash.skyos.ui.component.SkydownLottieCue

/** Finite signature light; no layout row, delayed controls or continuous background work. */
@Composable
internal fun HomeBrandSignature(displayFont: FontFamily) {
    Box(Modifier.fillMaxWidth()) {
        if (!HomeRivePilotEnabled) {
            SkydownLottieAccent(SkydownLottieCue.Horizon, Color.White,
                Modifier.fillMaxWidth().height(HomeOpeningSceneTokens.markHeight.dp)
                    .align(Alignment.BottomCenter).offset(y = (HomeOpeningSceneTokens.markHeight / 2).dp).alpha(0.65f))
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(HomeOpeningSceneTokens.brandSpacing.dp),
            verticalAlignment = Alignment.CenterVertically) {
            Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                modifier = Modifier.size(HomeOpeningSceneTokens.markWidth.dp, HomeOpeningSceneTokens.markHeight.dp))
            Text("22kydwn", fontFamily = displayFont, fontWeight = FontWeight.ExtraBold,
                fontSize = 24.sp, color = Color.White)
        }
    }
}
