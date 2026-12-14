package com.nash.skyos.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Kleines Original-Logo der Crew neben der Meta-Zeile. iOS: `ArtistAffiliationBadge` in `ArtistPageWorldHero.swift`. */
@Composable
internal fun ArtistAffiliationBadge(affiliation: com.nash.skyos.ui.model.ArtistAffiliation) {
    val label = if (affiliation == com.nash.skyos.ui.model.ArtistAffiliation.Skydown) "Skydown" else "ZweiZwei"
    val semantics = Modifier.semantics { contentDescription = label }
    when (affiliation) {
        // Logo liegt auf Schwarz: kreisrund zuschneiden, damit nur das Siegel bleibt.
        com.nash.skyos.ui.model.ArtistAffiliation.Zweizwei -> androidx.compose.foundation.Image(
            painter = androidx.compose.ui.res.painterResource(R.drawable.zweizwei_brand_logo),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = semantics.size(40.dp).clip(CircleShape),
        )
        // Skydown-Skyline ist dunkelblau und transparent: heller Kreis für den Dunkelmodus.
        com.nash.skyos.ui.model.ArtistAffiliation.Skydown -> Box(
            modifier = semantics.size(40.dp).clip(CircleShape).background(androidx.compose.ui.graphics.Color.White).padding(5.dp),
        ) {
            androidx.compose.foundation.Image(
                painter = androidx.compose.ui.res.painterResource(R.drawable.skydown_brand_logo),
                contentDescription = null,
                contentScale = ContentScale.Fit,
                modifier = Modifier.fillMaxSize(),
            )
        }
    }
}
