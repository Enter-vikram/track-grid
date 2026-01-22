package com.example.track_grid

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import java.time.Instant

class HealthConnectService(private val context: Context) {

    private val client: HealthConnectClient =
        HealthConnectClient.getOrCreate(context)

    suspend fun hasPermissions(): Boolean {
        val permissions = setOf(
            HealthPermission.getReadPermission(StepsRecord::class),
            HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class)
        )

        val granted = client.permissionController.getGrantedPermissions()
        return granted.containsAll(permissions)
    }

    suspend fun readStepsForDay(
        start: Instant,
        end: Instant
    ): Int {
        val response = client.readRecords(
            ReadRecordsRequest(
                recordType = StepsRecord::class,
                timeRangeFilter = TimeRangeFilter.between(start, end)
            )
        )

        return response.records.sumOf { it.count.toInt() }
    }

    suspend fun readActiveMinutesForDay(
        start: Instant,
        end: Instant
    ): Int {
        val response = client.readRecords(
            ReadRecordsRequest(
                recordType = ActiveCaloriesBurnedRecord::class,
                timeRangeFilter = TimeRangeFilter.between(start, end)
            )
        )

        // MVP proxy: calories ÷ 5 ≈ active minutes
        return response.records.sumOf {
            (it.energy.inKilocalories / 5).toInt()
        }
    }
}
