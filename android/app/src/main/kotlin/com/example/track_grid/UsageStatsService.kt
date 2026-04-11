package com.example.track_grid

import android.app.AppOpsManager
import android.app.usage.UsageStats
import android.app.usage.UsageStatsManager
import android.app.usage.UsageEvents
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Process
import java.util.*

class UsageStatsService(private val context: Context) {

    companion object {
        fun hasUsagePermission(context: Context): Boolean {
            val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val mode = appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName
            )
            return mode == AppOpsManager.MODE_ALLOWED
        }
    }

    fun getTodayUsage(): Map<String, Any> {
        if (!hasUsagePermission(context)) {
            return mapOf(
                "totalMinutes" to 0,
                "unlocks" to 0,
                "sessionLength" to 0
            )
        }

        val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val calendar = Calendar.getInstance()
        
        // Start of today
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        
        val endTime = System.currentTimeMillis()

        val usageStats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        var totalTimeInForeground = 0L
        var totalUnlocks = 0

        for (usageStat in usageStats) {
            if (usageStat.totalTimeInForeground > 0) {
                totalTimeInForeground += usageStat.totalTimeInForeground
            }
        }

        // Get events for unlock count
        val events = usageStatsManager.queryEvents(startTime, endTime)
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.KEYGUARD_HIDDEN) {
                totalUnlocks++
            }
        }

        val totalMinutes = (totalTimeInForeground / (1000 * 60)).toInt()
        val avgSessionLength = if (totalUnlocks > 0) totalMinutes / totalUnlocks else 0

        return mapOf(
            "totalMinutes" to totalMinutes,
            "unlocks" to totalUnlocks,
            "sessionLength" to avgSessionLength
        )
    }

    fun getAppUsageData(): List<Map<String, Any>> {
        if (!hasUsagePermission(context)) {
            return emptyList()
        }

        val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val packageManager = context.packageManager
        val calendar = Calendar.getInstance()
        
        // Start of today
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        
        val endTime = System.currentTimeMillis()

        val usageStats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        val appUsageList = mutableListOf<Map<String, Any>>()

        for (usageStat in usageStats) {
            if (usageStat.totalTimeInForeground > 0) {
                try {
                    val appInfo = packageManager.getApplicationInfo(usageStat.packageName, 0)
                    val appName = packageManager.getApplicationLabel(appInfo).toString()
                    val usageMinutes = (usageStat.totalTimeInForeground / (1000 * 60)).toInt()
                    
                    if (usageMinutes > 0) {
                        appUsageList.add(mapOf(
                            "appName" to appName,
                            "packageName" to usageStat.packageName,
                            "usageTimeMinutes" to usageMinutes
                        ))
                    }
                } catch (e: PackageManager.NameNotFoundException) {
                    // Skip apps that can't be found
                }
            }
        }

        // Sort by usage time descending
        return appUsageList.sortedByDescending { 
            it["usageTimeMinutes"] as Int 
        }
    }
}