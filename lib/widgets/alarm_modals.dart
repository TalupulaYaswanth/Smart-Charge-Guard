import 'dart:ui' show FontFeature;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../models/scheduled_alarm.dart';
import '../services/battery_service.dart';
import '../services/clock_alarm_service.dart';
import '../theme/smart_charge_theme.dart';

/// Shows the live Local Time Inspector bottom sheet when tapping the blue LOCAL TIME card.
void showLocalTimeInspectorSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const LocalTimeInspectorSheet(),
  );
}

/// Shows the custom dark-glass Alarm Configurator sheet when tapping SET ALARM or the center pill.
void showAlarmConfigSheet(
  BuildContext context, {
  required ScheduledAlarm alarm,
  required bool isNew,
  required String soundLabel,
  required VoidCallback onOpenSoundSelector,
  required Future<void> Function(ScheduledAlarm saved) onSave,
  Future<void> Function(String id)? onDelete,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AlarmConfigSheet(
      initialAlarm: alarm,
      isNew: isNew,
      soundLabel: soundLabel,
      onOpenSoundSelector: onOpenSoundSelector,
      onSave: onSave,
      onDelete: onDelete,
    ),
  );
}

/// Shows quick alarm & notification status when tapping the bell icon on the Dashboard header.
void showAlarmNotificationsSheet(
  BuildContext context, {
  required int targetPercentage,
  required bool isChargeGuardActive,
  required bool isBatteryOptimizationIgnored,
  required VoidCallback onDisableBatterySaver,
  required VoidCallback onToggleChargeGuard,
  required VoidCallback onTestAlarm,
  required VoidCallback onOpenAlarmsPage,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AlarmNotificationsSheet(
      targetPercentage: targetPercentage,
      isChargeGuardActive: isChargeGuardActive,
      isBatteryOptimizationIgnored: isBatteryOptimizationIgnored,
      onDisableBatterySaver: onDisableBatterySaver,
      onToggleChargeGuard: onToggleChargeGuard,
      onTestAlarm: onTestAlarm,
      onOpenAlarmsPage: onOpenAlarmsPage,
    ),
  );
}

class LocalTimeInspectorSheet extends StatelessWidget {
  const LocalTimeInspectorSheet({super.key});

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatOffset(Duration offset) {
    final sign = offset.isNegative ? '-' : '+';
    final absMin = offset.inMinutes.abs();
    final hours = (absMin ~/ 60).toString().padLeft(2, '0');
    final mins = (absMin % 60).toString().padLeft(2, '0');
    return 'UTC$sign$hours:$mins';
  }

  @override
  Widget build(BuildContext context) {
    final clockService = ClockAlarmService.instance;
    final batteryService = BatteryService.instance;

    return AnimatedBuilder(
      animation: Listenable.merge([
        clockService,
        clockService.nowNotifier,
        batteryService.batteryLevelNotifier,
        batteryService.isChargingNotifier,
      ]),
      builder: (context, _) {
        final now = clockService.nowNotifier.value;
        final use24h = clockService.use24HourFormat;
        final m = now.minute.toString().padLeft(2, '0');
        final s = now.second.toString().padLeft(2, '0');
        final hText = use24h
            ? now.hour.toString().padLeft(2, '0')
            : (now.hour % 12 == 0 ? 12 : now.hour % 12).toString().padLeft(2, '0');
        final period = use24h ? '24-HOUR' : (now.hour >= 12 ? 'PM' : 'AM');

        final dateLabel =
            '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}, ${now.year}';
        final offsetLabel = _formatOffset(now.timeZoneOffset);
        final nextAlarm = clockService.nextEnabledAlarm;

        final level = batteryService.batteryLevel;
        final charging = batteryService.isCharging;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: SmartChargeColors.bluePrimary.withOpacity(0.55), width: 1.4),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const GlowingDot(color: SmartChargeColors.bluePrimary, size: 10),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'LOCAL TIME INSPECTOR',
                          style: TextStyle(
                            color: SmartChargeColors.blueLabel,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    fillColor: SmartChargeColors.cardBlueFill.withOpacity(0.75),
                    borderColor: SmartChargeColors.bluePrimary.withOpacity(0.55),
                    padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$hText:$m:$s',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 42,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              period,
                              style: const TextStyle(
                                color: SmartChargeColors.blueBright,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            color: SmartChargeColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${now.timeZoneName} · $offsetLabel',
                          style: const TextStyle(
                            color: SmartChargeColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: SmartChargeColors.greenPrimary.withOpacity(0.32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'NEXT ALARM IN',
                                style: TextStyle(
                                  color: SmartChargeColors.greenLabel,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                nextAlarm != null
                                    ? nextAlarm.timeUntilNextString(now)
                                    : 'No Alarm Set',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (nextAlarm != null)
                                Text(
                                  nextAlarm.formattedTime(use24Hour: use24h),
                                  style: const TextStyle(
                                    color: SmartChargeColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: SmartChargeColors.bluePrimary.withOpacity(0.32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DEVICE BATTERY',
                                style: TextStyle(
                                  color: SmartChargeColors.blueLabel,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$level%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                charging ? 'Plugged in · Charging' : 'Unplugged',
                                style: TextStyle(
                                  color: charging
                                      ? SmartChargeColors.greenLabel
                                      : SmartChargeColors.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule_rounded, color: SmartChargeColors.blueGlow, size: 20),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Use 24-Hour Format',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Updates Dashboard clock and alarm readout',
                                style: TextStyle(
                                  color: SmartChargeColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: use24h,
                          activeColor: SmartChargeColors.blueGlow,
                          onChanged: (val) => clockService.setUse24HourFormat(val),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AlarmConfigSheet extends StatefulWidget {
  final ScheduledAlarm initialAlarm;
  final bool isNew;
  final String soundLabel;
  final VoidCallback onOpenSoundSelector;
  final Future<void> Function(ScheduledAlarm saved) onSave;
  final Future<void> Function(String id)? onDelete;

  const AlarmConfigSheet({
    super.key,
    required this.initialAlarm,
    required this.isNew,
    required this.soundLabel,
    required this.onOpenSoundSelector,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<AlarmConfigSheet> createState() => _AlarmConfigSheetState();
}

class _AlarmConfigSheetState extends State<AlarmConfigSheet> {
  late int _selectedHour12; // 1..12
  late bool _isPm;
  late int _hour24;
  late int _minute;
  late bool _enabled;
  late List<int> _repeatDays;
  late int _snoozeMinutes;
  late final TextEditingController _labelController;

  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late final FixedExtentScrollController _periodController;

  @override
  void initState() {
    super.initState();
    _hour24 = widget.initialAlarm.hour;
    _isPm = _hour24 >= 12;
    _selectedHour12 = (_hour24 % 12) == 0 ? 12 : (_hour24 % 12);
    _minute = widget.initialAlarm.minute;
    _enabled = widget.initialAlarm.enabled;
    _repeatDays = List<int>.from(widget.initialAlarm.repeatDays);
    _snoozeMinutes = widget.initialAlarm.snoozeMinutes;
    _labelController = TextEditingController(text: widget.initialAlarm.label);

    final initialHour12Index = _selectedHour12 - 1;
    final initialPeriodIndex = _isPm ? 1 : 0;

    _hourController = FixedExtentScrollController(initialItem: initialHour12Index);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
    _periodController = FixedExtentScrollController(initialItem: initialPeriodIndex);
  }

  @override
  void dispose() {
    _labelController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  void _updateHour24() {
    if (_isPm) {
      _hour24 = _selectedHour12 == 12 ? 12 : _selectedHour12 + 12;
    } else {
      _hour24 = _selectedHour12 == 12 ? 0 : _selectedHour12;
    }
    setState(() {});
  }

  void _toggleDay(int weekday) {
    setState(() {
      if (_repeatDays.contains(weekday)) {
        _repeatDays.remove(weekday);
      } else {
        _repeatDays.add(weekday);
        _repeatDays.sort();
      }
    });
  }

  Future<void> _save() async {
    final label = _labelController.text.trim().isEmpty
        ? 'Wake Up Alarm'
        : _labelController.text.trim();
    final updated = widget.initialAlarm.copyWith(
      hour: _hour24,
      minute: _minute,
      label: label,
      enabled: _enabled,
      repeatDays: _repeatDays,
      snoozeMinutes: _snoozeMinutes,
    );
    await widget.onSave(updated);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
    final previewAlarm = widget.initialAlarm.copyWith(
      hour: _hour24,
      minute: _minute,
      enabled: _enabled,
      repeatDays: _repeatDays,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1220),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(color: SmartChargeColors.greenPrimary.withOpacity(0.6), width: 1.4),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 46,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const GlowingDot(color: SmartChargeColors.greenPrimary, size: 10),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.isNew ? 'NEW ALARM' : 'CONFIGURE ALARM',
                        style: const TextStyle(
                          color: SmartChargeColors.greenLabel,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Switch(
                      value: _enabled,
                      activeColor: SmartChargeColors.greenGlow,
                      activeTrackColor: SmartChargeColors.greenPrimary.withOpacity(0.35),
                      onChanged: (val) => setState(() => _enabled = val),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Wheel time picker inside emerald glass container
                GlassCard(
                  fillColor: SmartChargeColors.cardGreenFill.withOpacity(0.68),
                  borderColor: SmartChargeColors.greenPrimary.withOpacity(0.45),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: SizedBox(
                    height: 148,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 44,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: SmartChargeColors.greenPrimary.withOpacity(0.14),
                            border: Border.all(
                              color: SmartChargeColors.greenPrimary.withOpacity(0.45),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: _hourController,
                                itemExtent: 42,
                                selectionOverlay: const SizedBox.shrink(),
                                onSelectedItemChanged: (idx) {
                                  _selectedHour12 = idx + 1;
                                  _updateHour24();
                                },
                                children: List.generate(12, (idx) {
                                  final h = (idx + 1).toString().padLeft(2, '0');
                                  return Center(
                                    child: Text(
                                      h,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const Text(
                              ':',
                              style: TextStyle(
                                color: SmartChargeColors.greenGlow,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: _minuteController,
                                itemExtent: 42,
                                looping: true,
                                selectionOverlay: const SizedBox.shrink(),
                                onSelectedItemChanged: (idx) => setState(() => _minute = idx),
                                children: List.generate(60, (idx) {
                                  final m = idx.toString().padLeft(2, '0');
                                  return Center(
                                    child: Text(
                                      m,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: _periodController,
                                itemExtent: 42,
                                selectionOverlay: const SizedBox.shrink(),
                                onSelectedItemChanged: (idx) {
                                  _isPm = idx == 1;
                                  _updateHour24();
                                },
                                children: const [
                                  Center(
                                    child: Text(
                                      'AM',
                                      style: TextStyle(
                                        color: SmartChargeColors.greenBright,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      'PM',
                                      style: TextStyle(
                                        color: SmartChargeColors.greenBright,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Center(
                  child: Text(
                    _enabled
                        ? 'Rings in ${previewAlarm.timeUntilNextString(DateTime.now())}'
                        : 'Alarm paused — toggle switch above to activate',
                    style: TextStyle(
                      color: _enabled ? SmartChargeColors.greenBright : SmartChargeColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Repeat days selector
                const Text(
                  'REPEAT DAYS',
                  style: TextStyle(
                    color: SmartChargeColors.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (idx) {
                    final day = idx + 1;
                    final selected = _repeatDays.contains(day);
                    final label = ScheduledAlarm.weekdayShortNames[idx];
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        child: GestureDetector(
                          onTap: () => _toggleDay(day),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: selected
                                  ? SmartChargeColors.greenPrimary.withOpacity(0.24)
                                  : Colors.white.withOpacity(0.05),
                              border: Border.all(
                                color: selected
                                    ? SmartChargeColors.greenPrimary.withOpacity(0.85)
                                    : Colors.white.withOpacity(0.10),
                              ),
                            ),
                            child: Text(
                              label.substring(0, 2),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected ? SmartChargeColors.greenBright : SmartChargeColors.textMuted,
                                fontSize: 11.5,
                                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _QuickPresetChip(
                      label: 'Weekdays',
                      onTap: () => setState(() => _repeatDays = [1, 2, 3, 4, 5]),
                    ),
                    _QuickPresetChip(
                      label: 'Every day',
                      onTap: () => setState(() => _repeatDays = [1, 2, 3, 4, 5, 6, 7]),
                    ),
                    _QuickPresetChip(
                      label: 'Weekends',
                      onTap: () => setState(() => _repeatDays = [6, 7]),
                    ),
                    _QuickPresetChip(
                      label: 'Once',
                      onTap: () => setState(() => _repeatDays = []),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Label input
                TextField(
                  controller: _labelController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Alarm Label',
                    labelStyle: const TextStyle(color: SmartChargeColors.textMuted),
                    filled: true,
                    fillColor: SmartChargeColors.cardFillStrong,
                    prefixIcon: const Icon(Icons.label_outline_rounded, color: SmartChargeColors.greenGlow, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: SmartChargeColors.greenPrimary),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Snooze & Sound row
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SNOOZE',
                              style: TextStyle(
                                color: SmartChargeColors.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [5, 10, 15].map((mins) {
                                final active = _snoozeMinutes == mins;
                                return GestureDetector(
                                  onTap: () => setState(() => _snoozeMinutes = mins),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: active
                                          ? SmartChargeColors.bluePrimary.withOpacity(0.28)
                                          : Colors.white.withOpacity(0.05),
                                      border: Border.all(
                                        color: active
                                            ? SmartChargeColors.blueGlow
                                            : Colors.white12,
                                      ),
                                    ),
                                    child: Text(
                                      '${mins}m',
                                      style: TextStyle(
                                        color: active ? Colors.white : SmartChargeColors.textMuted,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassCard(
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onOpenSoundSelector();
                        },
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        borderColor: SmartChargeColors.bluePrimary.withOpacity(0.35),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ALARM SOUND',
                              style: TextStyle(
                                color: SmartChargeColors.blueLabel,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                const Icon(Icons.music_note_rounded, size: 16, color: SmartChargeColors.blueBright),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    widget.soundLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    if (!widget.isNew && widget.onDelete != null) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SmartChargeColors.dangerLight,
                          side: BorderSide(color: SmartChargeColors.danger.withOpacity(0.6)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () async {
                          final deleteFn = widget.onDelete!;
                          await deleteFn(widget.initialAlarm.id);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        child: const Icon(Icons.delete_outline_rounded, size: 20),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SmartChargeColors.greenPrimary,
                          foregroundColor: const Color(0xFF041A10),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.check_rounded, size: 20),
                        label: const Text(
                          'SAVE ALARM',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickPresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickPresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: SmartChargeColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AlarmNotificationsSheet extends StatelessWidget {
  final int targetPercentage;
  final bool isChargeGuardActive;
  final bool isBatteryOptimizationIgnored;
  final VoidCallback onDisableBatterySaver;
  final VoidCallback onToggleChargeGuard;
  final VoidCallback onTestAlarm;
  final VoidCallback onOpenAlarmsPage;

  const _AlarmNotificationsSheet({
    required this.targetPercentage,
    required this.isChargeGuardActive,
    required this.isBatteryOptimizationIgnored,
    required this.onDisableBatterySaver,
    required this.onToggleChargeGuard,
    required this.onTestAlarm,
    required this.onOpenAlarmsPage,
  });

  @override
  Widget build(BuildContext context) {
    final clockService = ClockAlarmService.instance;
    final nextAlarm = clockService.nextEnabledAlarm;
    final now = clockService.nowNotifier.value;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: SmartChargeColors.bluePrimary.withOpacity(0.45), width: 1.3),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: SmartChargeColors.blueGlow, size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'ALERTS & STATUS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GlassCard(
                borderColor: SmartChargeColors.greenPrimary.withOpacity(0.35),
                child: Row(
                  children: [
                    const Icon(Icons.alarm_rounded, color: SmartChargeColors.greenGlow, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextAlarm != null
                                ? 'Next Alarm: ${nextAlarm.formattedTime(use24Hour: clockService.use24HourFormat)}'
                                : 'No Scheduled Alarms Active',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            nextAlarm != null
                                ? '${nextAlarm.label} · Rings in ${nextAlarm.timeUntilNextString(now)}'
                                : 'Tap below to configure a wake-up alarm.',
                            style: const TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onOpenAlarmsPage();
                      },
                      child: const Text('MANAGE', style: TextStyle(color: SmartChargeColors.greenGlow, fontWeight: FontWeight.w800, fontSize: 11.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GlassCard(
                borderColor: SmartChargeColors.bluePrimary.withOpacity(0.35),
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      color: isChargeGuardActive ? SmartChargeColors.blueGlow : SmartChargeColors.textMuted,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isChargeGuardActive
                                ? 'Charge Guard Active ($targetPercentage%)'
                                : 'Charge Guard Paused',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isChargeGuardActive
                                ? 'Monitors battery in sleep mode and alerts at $targetPercentage%.'
                                : 'Enable to protect your battery from overcharging.',
                            style: const TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onToggleChargeGuard();
                      },
                      child: Text(
                        isChargeGuardActive ? 'PAUSE' : 'ENABLE',
                        style: const TextStyle(color: SmartChargeColors.blueBright, fontWeight: FontWeight.w800, fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isBatteryOptimizationIgnored) ...[
                const SizedBox(height: 10),
                GlassCard(
                  borderColor: SmartChargeColors.warning.withOpacity(0.45),
                  child: Row(
                    children: [
                      const Icon(Icons.battery_alert_rounded, color: SmartChargeColors.warning, size: 22),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Disable Android Battery Saver for reliable sleep-mode alarms.',
                          style: TextStyle(color: SmartChargeColors.textSecondary, fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onDisableBatterySaver();
                        },
                        child: const Text('FIX', style: TextStyle(color: SmartChargeColors.warning, fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SmartChargeColors.bluePrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('TEST ALARM SOUND NOW', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                onPressed: () {
                  Navigator.of(context).pop();
                  onTestAlarm();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
