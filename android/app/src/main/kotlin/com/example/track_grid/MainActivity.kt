package com.example.track_grid

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val PERMISSIONS_CHANNEL = "track_grid/permissions"
    private val USAGE_CHANNEL = "track_grid/usage"
    private val HEALTH_CHANNEL = "track_grid/health"
    private val SPOTIFY_CHANNEL = "track_grid/spotify"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Permissions Channel
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PERMISSIONS_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasUsagePermission" -> {
                    val hasPermission = UsageStatsService.hasUsagePermission(this)
                    result.success(hasPermission)
                }
                "requestUsagePermission" -> {
                    try {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Usage Stats Channel
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            USAGE_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getScreenTimeData" -> {
                    try {
                        val usageService = UsageStatsService(this)
                        val data = usageService.getTodayUsage()
                        result.success(data)
                    } catch (e: Exception) {
                        result.success(mapOf(
                            "totalMinutes" to 0,
                            "unlocks" to 0,
                            "sessionLength" to 0
                        ))
                    }
                }
                "getAppUsageData" -> {
                    try {
                        val usageService = UsageStatsService(this)
                        val apps = usageService.getAppUsageData()
                        result.success(apps)
                    } catch (e: Exception) {
                        result.success(emptyList<Map<String, Any>>())
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Health Channel
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            HEALTH_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getFitnessData" -> {
                    try {
                        val healthService = HealthService(this)
                        val data = healthService.getFitnessData()
                        result.success(data)
                    } catch (e: Exception) {
                        result.success(emptyList<Map<String, Any>>())
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Spotify Channel
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SPOTIFY_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "connectSpotify" -> {
                    try {
                        val spotifyService = SpotifyService(this)
                        val success = spotifyService.connect()
                        result.success(success)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                "getCurrentPlayback" -> {
                    try {
                        val spotifyService = SpotifyService(this)
                        val playback = spotifyService.getCurrentPlayback()
                        result.success(playback)
                    } catch (e: Exception) {
                        result.success(null)
                    }
                }
                "togglePlayback" -> {
                    try {
                        val spotifyService = SpotifyService(this)
                        spotifyService.togglePlayback()
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
