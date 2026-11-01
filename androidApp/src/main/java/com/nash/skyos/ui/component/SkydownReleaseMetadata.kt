package com.nash.skyos.ui.component

import android.text.format.DateFormat
import java.time.LocalDate
import java.time.OffsetDateTime
import java.time.Year
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.time.format.DecimalStyle
import java.time.format.FormatStyle
import java.util.Locale

/** Latest valid provider release, without inventing missing date precision. */
internal fun skydownLatestReleaseDateText(
    values: List<String?>,
    locale: Locale = Locale.getDefault(),
): String? = values.mapNotNull { it?.trim() }.sortedDescending().asSequence()
    .mapNotNull { skydownReleaseDateText(it, locale) }.firstOrNull()

private val homeReleaseYear = Regex("^[0-9]{4}$")
private val homeReleaseMonth = Regex("^[0-9]{4}-[0-9]{2}$")
private val homeReleaseDay = Regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
private val homeReleaseTimestamp = Regex(
    "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\\.[0-9]+)?(Z|[+-][0-9]{2}:[0-9]{2})$",
)

/** Presentation-only release dates shared by Home and Artist; no provider access. */
internal fun skydownReleaseDateText(value: String?, locale: Locale = Locale.getDefault()): String? {
    val raw = value?.trim() ?: return null
    val year = raw.take(4).toIntOrNull() ?: return null
    if (year !in 1..9999) return null
    fun localizedSkeleton(skeleton: String): DateTimeFormatter = DateTimeFormatter
        .ofPattern(DateFormat.getBestDateTimePattern(locale, skeleton), locale)
        .withDecimalStyle(DecimalStyle.of(locale))
    val dayFormatter = DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM)
        .withLocale(locale).withDecimalStyle(DecimalStyle.of(locale))
    return runCatching {
        when {
            homeReleaseYear.matches(raw) -> Year.parse(raw).format(localizedSkeleton("y"))
            homeReleaseMonth.matches(raw) -> YearMonth.parse(raw).format(localizedSkeleton("yMMM"))
            homeReleaseDay.matches(raw) -> LocalDate.parse(raw).format(dayFormatter)
            homeReleaseTimestamp.matches(raw) -> OffsetDateTime.parse(raw).toLocalDate().format(dayFormatter)
            else -> null
        }
    }.getOrNull()
}
