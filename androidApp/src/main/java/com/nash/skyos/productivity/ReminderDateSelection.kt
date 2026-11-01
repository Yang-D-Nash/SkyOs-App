package com.nash.skyos.productivity

import java.util.Calendar
import java.util.TimeZone

/** Material calendar selection is a UTC day, not a local-midnight timestamp. */
object ReminderDateSelection {
    fun initialDay(dueMillis: Long, zone: TimeZone = TimeZone.getDefault()): Long {
        val local = Calendar.getInstance(zone).apply { timeInMillis = dueMillis }
        return Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear(); set(local.get(Calendar.YEAR), local.get(Calendar.MONTH), local.get(Calendar.DAY_OF_MONTH))
        }.timeInMillis
    }

    fun applyingDay(dueMillis: Long, selectedUTC: Long, zone: TimeZone = TimeZone.getDefault()): Long {
        val day = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply { timeInMillis = selectedUTC }
        return Calendar.getInstance(zone).apply {
            timeInMillis = dueMillis
            set(day.get(Calendar.YEAR), day.get(Calendar.MONTH), day.get(Calendar.DAY_OF_MONTH))
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
    }
}
