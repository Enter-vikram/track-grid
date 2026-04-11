package com.example.track_grid

import android.content.Context

class SpotifyService(private val context: Context) {

    fun connect(): Boolean {
        // Return false for now - Spotify integration not yet implemented
        return false
    }

    fun getCurrentPlayback(): Map<String, Any>? {
        // Return null (no playback) for now
        return null
    }

    fun togglePlayback() {
        // No-op for now
    }
}