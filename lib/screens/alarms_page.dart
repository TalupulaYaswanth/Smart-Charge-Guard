import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../models/scheduled_alarm.dart';
import '../services/clock_alarm_service.dart';
import '../theme/smart_charge_theme.dart';
import '../widgets/alarm_modals.dart';

class AlarmsPage extends StatelessWidget {
  final VoidCallback onMenuTap;
  final String soundLabel;
  final VoidCallback onOpenSoundSelector;

  const AlarmsPage({
    super.key,
    required this.onMenuTap,
    required this.soundLabel,
    required this.onOpenSoundSelector,
  });

  void _openAddAlarm(BuildContext context) {
    final clockService = ClockAlarmService.instance;
    final newAlarm = ScheduledAlarm(
      id: 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      hour: 8,
      minute: 30,
      label: 'Morning Alarm',
      enabled: true,
      repeatDays: const [1, 2, 3, 4, 5],
      snoozeMinutes: 5,
    );
    showAlarmConfigSheet(
      context,
      alarm: newAlarm,
      isNew: true,
      soundLabel: soundLabel,
      onOpenSoundSelector: onOpenSoundSelector,
      onSave: (saved) async {
        await clockService.addAlarm(saved, makePrimary: false);
      },
    );
  }

  void _openEditAlarm(BuildContext context, ScheduledAlarm alarm) {
    final clockService = ClockAlarmService.instance;
    showAlarmConfigSheet(
      context,
      alarm: alarm,
      isNew: false,
      soundLabel: soundLabel,
      onOpenSoundSelector: onOpenSoundSelector,
      onSave: (updated) async {
        await clockService.updateAlarm(updated);
      },
      onDelete: clockService.alarms.length > 1
          ? (id) async {
              await clockService.deleteAlarm(id);
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final clockService = ClockAlarmService.instance;

    return AnimatedBuilder(
      animation: Listenable.merge([clockService, clockService.nowNotifier]),
      builder: (context, _) {
        final now = clockService.nowNotifier.value;
        final alarms = clockService.alarms;
        final primaryId = clockService.primaryAlarmId;
        final nextAlarm = clockService.nextEnabledAlarm;
        final use24h = clockService.use24HourFormat;

        return SafeArea(
          child: Column(
            children: [
              SmartPageTopBar(
                title: 'Alarms & Schedule',
                subtitle: 'Green ring synced with your primary alarm',
                onMenuTap: onMenuTap,
                actions: [
                  GlassCard(
                    onTap: () => _openAddAlarm(context),
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    fillColor: SmartChargeColors.greenPrimary.withOpacity(0.18),
                    borderColor: SmartChargeColors.greenPrimary.withOpacity(0.65),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, color: SmartChargeColors.greenBright, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'ADD',
                          style: TextStyle(
                            color: SmartChargeColors.greenBright,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    // Next alarm countdown hero card
                    GlassCard(
                      borderRadius: 20,
                      fillColor: SmartChargeColors.cardGreenFill.withOpacity(0.75),
                      borderColor: (nextAlarm != null
                              ? SmartChargeColors.greenPrimary
                              : SmartChargeColors.borderSubtle)
                          .withOpacity(nextAlarm != null ? 0.55 : 0.6),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SmartChargeColors.greenPrimary.withOpacity(0.16),
                              border: Border.all(
                                color: SmartChargeColors.greenPrimary.withOpacity(0.5),
                              ),
                            ),
                            child: Icon(
                              nextAlarm != null
                                  ? Icons.alarm_on_rounded
                                  : Icons.alarm_off_rounded,
                              color: nextAlarm != null
                                  ? SmartChargeColors.greenGlow
                                  : SmartChargeColors.textMuted,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextAlarm != null ? 'NEXT ALARM RING' : 'ALL ALARMS PAUSED',
                                  style: TextStyle(
                                    color: nextAlarm != null
                                        ? SmartChargeColors.greenLabel
                                        : SmartChargeColors.textMuted,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  nextAlarm != null
                                      ? 'In ${nextAlarm.timeUntilNextString(now)}'
                                      : 'Enable an alarm below to activate',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (nextAlarm != null)
                                  Text(
                                    '${nextAlarm.formattedTime(use24Hour: use24h)} · ${nextAlarm.label}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: SmartChargeColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        'SAVED ALARMS',
                        style: TextStyle(
                          color: SmartChargeColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),

                    ...alarms.map((alarm) {
                      final isPrimary = alarm.id == primaryId;
                      final parts = alarm.formattedParts(use24Hour: use24h);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          onTap: () => _openEditAlarm(context, alarm),
                          borderRadius: 18,
                          fillColor: isPrimary
                              ? SmartChargeColors.cardGreenFill.withOpacity(0.62)
                              : SmartChargeColors.cardFill.withOpacity(0.72),
                          borderColor: isPrimary
                              ? SmartChargeColors.greenPrimary.withOpacity(alarm.enabled ? 0.72 : 0.35)
                              : SmartChargeColors.borderSubtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          parts.$1,
                                          style: TextStyle(
                                            color: alarm.enabled
                                                ? Colors.white
                                                : SmartChargeColors.textMuted,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                        if (parts.$2.isNotEmpty) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            parts.$2,
                                            style: TextStyle(
                                              color: alarm.enabled
                                                  ? SmartChargeColors.greenBright
                                                  : SmartChargeColors.textMuted,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: alarm.enabled,
                                    activeColor: SmartChargeColors.greenGlow,
                                    activeTrackColor: SmartChargeColors.greenPrimary.withOpacity(0.32),
                                    inactiveThumbColor: Colors.white38,
                                    inactiveTrackColor: Colors.white12,
                                    onChanged: (val) => clockService.toggleAlarm(alarm.id, val),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          alarm.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: alarm.enabled
                                                ? SmartChargeColors.textSecondary
                                                : SmartChargeColors.textMuted,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          alarm.formattedRepeatDays,
                                          style: const TextStyle(
                                            color: SmartChargeColors.textMuted,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isPrimary)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: SmartChargeColors.greenPrimary.withOpacity(0.18),
                                        border: Border.all(
                                          color: SmartChargeColors.greenPrimary.withOpacity(0.55),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GlowingDot(color: SmartChargeColors.greenPrimary, size: 7),
                                          SizedBox(width: 6),
                                          Text(
                                            'ON DIAL',
                                            style: TextStyle(
                                              color: SmartChargeColors.greenBright,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        minimumSize: const Size(0, 32),
                                      ),
                                      onPressed: () => clockService.setPrimaryAlarm(alarm.id),
                                      child: const Text(
                                        'SHOW ON DIAL',
                                        style: TextStyle(
                                          color: SmartChargeColors.blueBright,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 8),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderColor: SmartChargeColors.bluePrimary.withOpacity(0.25),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: SmartChargeColors.blueGlow, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Alarms ring using your selected Alarm Sound source (Spotify, JioSaavn, YouTube Music, or Crystal Chime).',
                              style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
