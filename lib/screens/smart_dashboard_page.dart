import 'package:flutter/material.dart';
import '../models/scheduled_alarm.dart';
import '../services/battery_service.dart';
import '../services/clock_alarm_service.dart';
import '../theme/smart_charge_theme.dart';
import '../widgets/alarm_modals.dart';
import '../widgets/smart_charge_dial.dart';

/// Main Smart Charge Alarm Dashboard matching the dark blue/emerald glassmorphic dual-ring UI.
class SmartDashboardPage extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenSoundSelector;
  final VoidCallback onOpenAlarmsPage;
  final VoidCallback onToggleChargeGuard;
  final VoidCallback onDisableBatterySaver;
  final VoidCallback onTestAlarm;
  final VoidCallback onStopAlarm;
  final bool isChargeGuardActive;
  final bool isBatteryOptimizationIgnored;
  final int targetPercentage;
  final String soundShortLabel;

  const SmartDashboardPage({
    super.key,
    required this.onMenuTap,
    required this.onOpenSettings,
    required this.onOpenSoundSelector,
    required this.onOpenAlarmsPage,
    required this.onToggleChargeGuard,
    required this.onDisableBatterySaver,
    required this.onTestAlarm,
    required this.onStopAlarm,
    required this.isChargeGuardActive,
    required this.isBatteryOptimizationIgnored,
    required this.targetPercentage,
    required this.soundShortLabel,
  });

  @override
  Widget build(BuildContext context) {
    final clockService = ClockAlarmService.instance;
    final batteryService = BatteryService.instance;

    return AnimatedBuilder(
      animation: Listenable.merge([
        clockService,
        clockService.nowNotifier,
        clockService.firingAlarmNotifier,
        batteryService.alarmTriggeredNotifier,
      ]),
      builder: (context, _) {
        final now = clockService.nowNotifier.value;
        final primaryAlarm = clockService.primaryAlarm;
        final isAlarmRinging = batteryService.alarmTriggeredNotifier.value;
        final firingClockAlarm = clockService.firingAlarmNotifier.value;

        return SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Top Header Cards: [≡ DASHBOARD]  [DASHBOARD ⚙ 🔔 / Smart Charge · Sound / ALARM CONTROLS]
                          _TopHeaderRow(
                            isChargeGuardActive: isChargeGuardActive,
                            soundShortLabel: soundShortLabel,
                            onMenuTap: onMenuTap,
                            onOpenSettings: onOpenSettings,
                            onOpenNotifications: () => showAlarmNotificationsSheet(
                              context,
                              targetPercentage: targetPercentage,
                              isChargeGuardActive: isChargeGuardActive,
                              isBatteryOptimizationIgnored: isBatteryOptimizationIgnored,
                              onDisableBatterySaver: onDisableBatterySaver,
                              onToggleChargeGuard: onToggleChargeGuard,
                              onTestAlarm: onTestAlarm,
                              onOpenAlarmsPage: onOpenAlarmsPage,
                            ),
                            onToggleChargeGuard: onToggleChargeGuard,
                            onOpenSoundSelector: onOpenSoundSelector,
                          ),

                          const SizedBox(height: 16),

                          // Active ringing banner (battery threshold or scheduled clock alarm)
                          if (isAlarmRinging || firingClockAlarm != null)
                            _ActiveAlarmBanner(
                              firingClockAlarm: firingClockAlarm,
                              targetPercentage: targetPercentage,
                              onSnooze: firingClockAlarm != null
                                  ? () => clockService.snoozeFiringAlarm()
                                  : null,
                              onDismiss: onStopAlarm,
                            ),

                          // 2. Legend Banner Card: SMART CHARGE ALARM
                          GlassCard(
                            borderRadius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            fillColor: SmartChargeColors.cardFillStrong.withOpacity(0.72),
                            borderColor: SmartChargeColors.borderSubtle,
                            child: const Column(
                              children: [
                                Text(
                                  'SMART CHARGE ALARM',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 16,
                                  runSpacing: 6,
                                  children: [
                                    _LegendItem(
                                      color: SmartChargeColors.bluePrimary,
                                      text: 'Blue Layer: Live Local Time',
                                    ),
                                    _LegendItem(
                                      color: SmartChargeColors.greenPrimary,
                                      text: 'Green Layer: Set Alarm Time',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // 3. Callout Cards + Dashed Connectors + Dual-Layer Glowing Dial
                          SmartChargeDialSection(
                            now: now,
                            alarm: primaryAlarm,
                            use24HourFormat: clockService.use24HourFormat,
                            onInspectLocalTime: () => showLocalTimeInspectorSheet(context),
                            onConfigureAlarm: () => showAlarmConfigSheet(
                              context,
                              alarm: primaryAlarm,
                              isNew: false,
                              soundLabel: soundShortLabel,
                              onOpenSoundSelector: onOpenSoundSelector,
                              onSave: (updated) async {
                                await clockService.updateAlarm(updated);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        updated.enabled
                                            ? 'Alarm set for ${updated.formattedTime(use24Hour: clockService.use24HourFormat)}'
                                            : 'Alarm turned off',
                                      ),
                                      backgroundColor: SmartChargeColors.greenPrimary,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      // 4. Bottom Action Pill Button
                      Padding(
                        padding: const EdgeInsets.only(top: 22, bottom: 4),
                        child: Center(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: isAlarmRinging ? onStopAlarm : onTestAlarm,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  color: isAlarmRinging
                                      ? SmartChargeColors.danger.withOpacity(0.22)
                                      : SmartChargeColors.cardFillStrong.withOpacity(0.68),
                                  border: Border.all(
                                    color: isAlarmRinging
                                        ? SmartChargeColors.dangerLight.withOpacity(0.85)
                                        : SmartChargeColors.borderSubtle,
                                    width: 1.1,
                                  ),
                                  boxShadow: isAlarmRinging
                                      ? [
                                          BoxShadow(
                                            color: SmartChargeColors.danger.withOpacity(0.35),
                                            blurRadius: 16,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isAlarmRinging
                                          ? Icons.stop_circle_rounded
                                          : Icons.alarm_rounded,
                                      size: 16,
                                      color: isAlarmRinging
                                          ? SmartChargeColors.dangerLight
                                          : SmartChargeColors.textSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        isAlarmRinging
                                            ? 'Stop Active Alarm'
                                            : (isChargeGuardActive
                                                ? 'Test Alarm / Charge Guard Active'
                                                : 'Test Alarm / Charge Guard Paused'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isAlarmRinging
                                              ? Colors.white
                                              : SmartChargeColors.textSecondary,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TopHeaderRow extends StatelessWidget {
  final bool isChargeGuardActive;
  final String soundShortLabel;
  final VoidCallback onMenuTap;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenNotifications;
  final VoidCallback onToggleChargeGuard;
  final VoidCallback onOpenSoundSelector;

  const _TopHeaderRow({
    required this.isChargeGuardActive,
    required this.soundShortLabel,
    required this.onMenuTap,
    required this.onOpenSettings,
    required this.onOpenNotifications,
    required this.onToggleChargeGuard,
    required this.onOpenSoundSelector,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left card: Hamburger ≡ + DASHBOARD (opens left sidebar Drawer)
        GlassCard(
          onTap: onMenuTap,
          borderRadius: 15,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          fillColor: SmartChargeColors.cardFillStrong.withOpacity(0.76),
          borderColor: SmartChargeColors.borderSubtle,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'DASHBOARD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Right card: ALARM CONTROLS mini panel
        Expanded(
          child: GlassCard(
            borderRadius: 15,
            padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
            fillColor: SmartChargeColors.cardFillStrong.withOpacity(0.76),
            borderColor: SmartChargeColors.borderSubtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'DASHBOARD',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    _MiniIconButton(
                      icon: Icons.settings_outlined,
                      tooltip: 'Settings',
                      onTap: onOpenSettings,
                    ),
                    const SizedBox(width: 6),
                    _MiniIconButton(
                      icon: Icons.notifications_outlined,
                      tooltip: 'Alerts & Status',
                      onTap: onOpenNotifications,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: _HeaderControlPill(
                        label: 'Smart Charge',
                        active: isChargeGuardActive,
                        accentColor: SmartChargeColors.bluePrimary,
                        onTap: onToggleChargeGuard,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: _HeaderControlPill(
                        label: 'Sound: $soundShortLabel',
                        active: false,
                        accentColor: SmartChargeColors.textSecondary,
                        onTap: onOpenSoundSelector,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                const Text(
                  'ALARM CONTROLS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SmartChargeColors.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Icon(
            icon,
            color: Colors.white.withOpacity(0.86),
            size: 17,
          ),
        ),
      ),
    );
  }
}

class _HeaderControlPill extends StatelessWidget {
  final String label;
  final bool active;
  final Color accentColor;
  final VoidCallback onTap;

  const _HeaderControlPill({
    required this.label,
    required this.active,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          color: active
              ? accentColor.withOpacity(0.24)
              : Colors.white.withOpacity(0.05),
          border: Border.all(
            color: active
                ? SmartChargeColors.blueGlow.withOpacity(0.9)
                : Colors.white.withOpacity(0.24),
            width: 1.0,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: SmartChargeColors.bluePrimary.withOpacity(0.28),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: active ? Colors.white : SmartChargeColors.textSecondary,
              fontSize: 9.8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlowingDot(color: color, size: 9.5),
        const SizedBox(width: 7),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ActiveAlarmBanner extends StatelessWidget {
  final ScheduledAlarm? firingClockAlarm;
  final int targetPercentage;
  final VoidCallback? onSnooze;
  final VoidCallback onDismiss;

  const _ActiveAlarmBanner({
    required this.firingClockAlarm,
    required this.targetPercentage,
    required this.onSnooze,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isClockAlarm = firingClockAlarm != null;
    final title = isClockAlarm
        ? '${firingClockAlarm!.label.toUpperCase()} RINGING!'
        : 'BATTERY HIT $targetPercentage%!';
    final subtitle = isClockAlarm
        ? 'Scheduled time reached (${firingClockAlarm!.formattedTime()}).'
        : 'Unplug charger now to protect battery health.';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF1744), Color(0xFFFF5252)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF1744).withOpacity(0.45),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isClockAlarm ? Icons.alarm_on_rounded : Icons.warning_amber_rounded,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11.5),
                ),
              ],
            ),
          ),
          if (onSnooze != null) ...[
            const SizedBox(width: 6),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 34),
              ),
              onPressed: onSnooze,
              child: const Text('SNOOZE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
            ),
          ],
          const SizedBox(width: 4),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.red.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 34),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: onDismiss,
            child: const Text('STOP', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5)),
          ),
        ],
      ),
    );
  }
}
