package com.example.track_grid

import android.content.Context

class HealthService(private val context: Context) {

    fun getFitnessData(): List<Map<String, Any>> {
        // Return empty for now - will be implemented with Health Connect
        return emptyList()
    }
}