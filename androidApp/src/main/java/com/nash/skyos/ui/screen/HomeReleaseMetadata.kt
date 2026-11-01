package com.nash.skyos.ui.screen

import com.nash.skyos.ui.component.skydownReleaseDateText
import java.util.Locale

/** Home composition only; shared formatting retains provider date precision. */
internal fun homeReleaseLine(
    collectionName: String?,
    releaseDate: String?,
    locale: Locale = Locale.getDefault(),
): String = listOfNotNull(
    collectionName?.trim()?.takeIf { it.isNotEmpty() },
    skydownReleaseDateText(releaseDate, locale),
).joinToString(" · ")
