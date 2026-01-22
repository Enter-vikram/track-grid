package com.example.track_grid

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val USAGE_ACCESS_CHANNEL = "track_grid/usage_access"
    private val USAGE_CHANNEL = "track_grid/usage"
    private val HEALTH_CHANNEL = "track_grid/health"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        /* ------------------------------------------------
         * Usage Access Permission (Settings Screen)
         * ------------------------------------------------ */
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            USAGE_ACCESS_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUsageAccessSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error(
                            "USAGE_ACCESS_ERROR",
                            "Unable to open Usage Access settings",
                            e.message
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }

        /* ------------------------------------------------
         * Screen Time / App Usage (REAL DATA)
         * ------------------------------------------------ */
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            USAGE_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getScreenTimeData" -> {
                    try {
                        val now = System.currentTimeMillis()

                        // Start of today (00:00)
                        val startOfDay =
                            now - (now % (24 * 60 * 60 * 1000))

                        val usageService = UsageStatsService(this)
                        val (totalMinutes, appUsage) =
                            usageService.readUsageForDay(startOfDay, now)

                        val response = hashMapOf<String, Any>(
                            "totalMinutes" to totalMinutes,
                            "apps" to appUsage
                        )

                        result.success(response)
                    } catch (e: Exception) {
                        result.error(
                            "USAGE_ERROR",
                            "Failed to fetch usage stats",
                            e.message
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }

        /* ------------------------------------------------
         * Health / Fitness (STUB — safe to expand later)
         * ------------------------------------------------ */
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            HEALTH_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getFitnessData" -> {
                    // Health Connect / Google Fit will go here
                    // Returning empty data for now
                    result.success(emptyMap<String, Any>())
                }
                else -> result.notImplemented()
            }
        }
    }
}
