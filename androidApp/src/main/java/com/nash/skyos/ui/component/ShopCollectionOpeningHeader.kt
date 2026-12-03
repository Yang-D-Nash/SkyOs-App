package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText

object ShopCollectionSceneTokens {
    val markSize = 52.dp
    val campaignLead = 230.dp
    val campaignHeight = 420.dp
    val featuredHeight = 300.dp
    val accessibleFeaturedHeight = 240.dp
    val thumbnailHeight = 112.dp
    val shelfWidth = 144.dp
    val accessibleShelfWidth = 200.dp
    val galleryMaximumHeight = 390.dp
    val galleryMinimumHeight = 240.dp
    const val galleryWidthScale = 1f
}

/** Collection identity, not operations. Product selection follows immediately. */
@Composable
fun ShopCollectionOpeningHeader(eyebrow: String, title: String, subtitle: String,
    detail: String?, backgroundImageUrl: String?) {
    val scheme = MaterialTheme.colorScheme
    val hasCampaign = !backgroundImageUrl.isNullOrBlank()
    androidx.compose.foundation.layout.Box(Modifier.fillMaxWidth().testTag("shop.collection.opening")) {
        if (hasCampaign) SkydownWorldPhoto(world = SkydownAtmosphereWorld.Shop,
            backgroundImageUrl = backgroundImageUrl,
            modifier = Modifier.fillMaxWidth().height(ShopCollectionSceneTokens.campaignHeight).skydownWorldPhotoBleed().skydownCinematicArrival())
        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (hasCampaign) Spacer(Modifier.height(ShopCollectionSceneTokens.campaignLead))
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Image(painterResource(R.drawable.skydown_x22_brand_logo), contentDescription = null,
                    contentScale = ContentScale.Fit, modifier = Modifier.size(ShopCollectionSceneTokens.markSize))
                Text(eyebrow, style = SkydownSectionEyebrowTextStyle,
                    color = scheme.skydownSecondaryText())
            }
            SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
            Text(title, style = SkydownCinemaEditorialTextStyle,
                color = scheme.skydownText(), modifier = Modifier.semantics { heading() })
            Text(subtitle, style = MaterialTheme.typography.bodyLarge,
                color = scheme.skydownSecondaryText())
            if (!detail.isNullOrBlank()) Text(detail, style = SkydownBodyCaptionTextStyle,
                color = scheme.skydownSecondaryText())
        }
    }
}
