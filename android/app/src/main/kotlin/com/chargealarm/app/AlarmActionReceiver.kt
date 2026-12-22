package com.chargealarm.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class AlarmActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        when (intent?.action) {
            BatteryMonitoringService.ACTION_STOP_ALARM -> {
                BatteryMonitoringService.stopAlarm(context)
            }
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                val prefs = context.getSharedPreferences(
                    BatteryMonitoringService.PREFS_NAME,
                    Context.MODE_PRIVATE
                )
                val enabled = prefs.getBoolean("flutter.alarm_protection_enabled", true)
                if (enabled) {
                    val targetLevel = prefs.getLong(BatteryMonitoringService.PREF_TARGET, 80L).toInt()
                    val musicPlatform = prefs.getString(
                        BatteryMonitoringService.PREF_PLATFORM,
                        BatteryMonitoringService.DEFAULT_PLATFORM
                    ) ?: BatteryMonitoringService.DEFAULT_PLATFORM
                    val rawUri = prefs.getString(BatteryMonitoringService.PREF_URI, "") ?: ""
                    val storedMode = prefs.getString(BatteryMonitoringService.PREF_TRIGGER_MODE, null)
                    val resolvedMode = BatteryMonitoringService.resolveTriggerMode(
                        storedMode,
                        musicPlatform,
                        rawUri
                    )
                    val sanitizedUri = if (resolvedMode == BatteryMonitoringService.MODE_DEFAULT) "" else rawUri
                    BatteryMonitoringService.startMonitoring(
                        context,
                        targetLevel,
                        musicPlatform,
                        sanitizedUri,
                        resolvedMode
                    )
                }
            }
        }
    }
}
