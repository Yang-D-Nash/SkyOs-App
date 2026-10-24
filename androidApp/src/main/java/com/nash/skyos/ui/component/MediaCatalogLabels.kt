package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
internal fun mediaCatalogCategoryLabel(category: String): String = when (category) {
    "music" -> stringResource(R.string.media_category_music)
    "performance" -> stringResource(R.string.media_category_performance)
    "backstage" -> stringResource(R.string.media_category_backstage)
    "film" -> stringResource(R.string.media_category_film)
    else -> category
}
