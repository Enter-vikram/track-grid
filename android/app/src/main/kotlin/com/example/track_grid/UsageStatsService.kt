package com.example.track_grid

import android.app.usage.UsageStats
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build

class UsageStatsService(private val context: Context) {

    private val usageStatsManager =
        context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

    fun readUsageForDay(start: Long, end: Long): Pair<Int, Map<String, Int>> {
        val stats: List<UsageStats> =
            usageStatsManager.queryUsageStats(
                UsageStatsManager.INTERVAL_DAILY,
                start,
                end
            )

        var totalMinutes = 0
        val appUsage = mutableMapOf<String, Int>()

        for (usage in stats) {
            val millis = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                usage.totalTimeVisible
            } else {
                usage.totalTimeInForeground
            }

            val minutes = (millis / 1000 / 60).toInt()
            if (minutes <= 0) continue

            totalMinutes += minutes
            appUsage[usage.packageName] =
                (appUsage[usage.packageName] ?: 0) + minutes
        }

        return Pair(totalMinutes, appUsage)
    }
}
