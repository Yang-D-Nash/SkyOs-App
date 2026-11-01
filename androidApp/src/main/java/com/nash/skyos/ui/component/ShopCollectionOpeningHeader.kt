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
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText

object ShopCollectionSceneTokens {
    val markSize = 52.dp
    val campaignLead = 120.dp
    val campaignHeight = 260.dp
    val featuredHeight = 300.dp
    val accessibleFeaturedHeight = 240.dp
    val thumbnailHeight = 112.dp
    val shelfWidth = 144.dp
    val accessibleShelfWidth = 200.dp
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
            modifier = Modifier.fillMaxWidth().height(ShopCollectionSceneTokens.campaignHeight))
        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (hasCampaign) Spacer(Modifier.height(ShopCollectionSceneTokens.campaignLead))
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Image(painterResource(R.drawable.skydown_x22_brand_logo), contentDescription = null,
                    contentScale = ContentScale.Fit, modifier = Modifier.size(ShopCollectionSceneTokens.markSize))
                Text(eyebrow, style = MaterialTheme.typography.labelSmall,
                    color = scheme.skydownSecondaryText())
            }
            Text(title, style = SkydownSectionTitleTextStyle.copy(
                fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 44.sp),
                color = scheme.skydownText(), modifier = Modifier.semantics { heading() })
            Text(subtitle, style = MaterialTheme.typography.bodyLarge,
                color = scheme.skydownSecondaryText())
            if (!detail.isNullOrBlank()) Text(detail, style = MaterialTheme.typography.bodySmall,
                color = scheme.skydownSecondaryText())
        }
    }
}
