import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scheduled_alarm.dart';
import 'battery_service.dart';

class ClockAlarmService extends ChangeNotifier {
  static ClockAlarmService? _instance;
  static ClockAlarmService get instance => _instance ??= ClockAlarmService._();

  static const String _keyAlarmsList = 'clock_alarms_list';
  static const String _keyPrimaryAlarmId = 'clock_primary_alarm_id';
  static const String _keyUse24Hour = 'clock_use_24h';

  ClockAlarmService._();

  final ValueNotifier<DateTime> nowNotifier = ValueNotifier<DateTime>(DateTime.now());
  final ValueNotifier<ScheduledAlarm?> firingAlarmNotifier = ValueNotifier<ScheduledAlarm?>(null);

  List<ScheduledAlarm> _alarms = [ScheduledAlarm.defaultAlarm];
  String _primaryAlarmId = ScheduledAlarm.defaultAlarm.id;
  bool _use24HourFormat = false;
  Timer? _clockTimer;
  String? _lastFiredKey;
  bool _initialized = false;

  List<ScheduledAlarm> get alarms => List.unmodifiable(_alarms);
  String get primaryAlarmId => _primaryAlarmId;
  bool get use24HourFormat => _use24HourFormat;

  ScheduledAlarm get primaryAlarm {
    for (final alarm in _alarms) {
      if (alarm.id == _primaryAlarmId) return alarm;
    }
    if (_alarms.isNotEmpty) return _alarms.first;
    return ScheduledAlarm.defaultAlarm;
  }

  ScheduledAlarm? get nextEnabledAlarm {
    final now = nowNotifier.value;
    ScheduledAlarm? best;
    DateTime? bestTime;
    for (final alarm in _alarms) {
      if (!alarm.enabled) continue;
      final candidate = alarm.nextTriggerDateTime(now);
      if (bestTime == null || candidate.isBefore(bestTime)) {
        bestTime = candidate;
        best = alarm;
      }
    }
    return best;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    final prefs = await SharedPreferences.getInstance();
    _use24HourFormat = prefs.getBool(_keyUse24Hour) ?? false;

    final rawList = prefs.getString(_keyAlarmsList);
    if (rawList != null && rawList.isNotEmpty) {
      try {
        final decoded = json.decode(rawList);
        if (decoded is List) {
          final parsed = <ScheduledAlarm>[];
          for (final item in decoded) {
            if (item is Map) {
              parsed.add(ScheduledAlarm.fromMap(Map<String, dynamic>.from(item)));
            }
          }
          if (parsed.isNotEmpty) {
            _alarms = parsed;
          }
        }
      } catch (e) {
        debugPrint('ClockAlarmService parse error: $e');
      }
    }

    _primaryAlarmId = prefs.getString(_keyPrimaryAlarmId) ?? _alarms.first.id;
    if (!_alarms.any((a) => a.id == _primaryAlarmId)) {
      _primaryAlarmId = _alarms.first.id;
    }

    BatteryService.instance.alarmTriggeredNotifier.addListener(_syncBatteryAlarmState);

    _startClockTicker();
    notifyListeners();
  }

  void _syncBatteryAlarmState() {
    if (!BatteryService.instance.alarmTriggeredNotifier.value &&
        firingAlarmNotifier.value != null) {
      firingAlarmNotifier.value = null;
    }
  }

  void _startClockTicker() {
    _clockTimer?.cancel();
    nowNotifier.value = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      nowNotifier.value = now;
      _checkScheduledAlarms(now);
    });
  }

  Future<void> _checkScheduledAlarms(DateTime now) async {
    if (now.second > 2) return;

    for (final alarm in List<ScheduledAlarm>.from(_alarms)) {
      if (!alarm.enabled) continue;
      if (alarm.hour != now.hour || alarm.minute != now.minute) continue;
      if (alarm.repeatDays.isNotEmpty && !alarm.repeatDays.contains(now.weekday)) {
        continue;
      }

      final fireKey =
          '${now.year}-${now.month}-${now.day}-${alarm.hour}-${alarm.minute}-${alarm.id}';
      if (_lastFiredKey == fireKey) continue;
      _lastFiredKey = fireKey;

      firingAlarmNotifier.value = alarm;
      final prefs = await SharedPreferences.getInstance();
      final platform =
          prefs.getString('music_platform') ?? BatteryService.defaultPlatform;
      final rawUri = prefs.getString('music_uri') ?? '';
      final storedMode = prefs.getString('alarm_trigger_mode');
      final resolvedMode = BatteryService.resolveTriggerMode(
        platform,
        rawUri,
        explicitMode: storedMode,
      );
      final sanitizedUri =
          resolvedMode == BatteryService.modeDefault ? '' : rawUri.trim();
      await BatteryService.instance.triggerMusicPlayback(
        platform,
        sanitizedUri,
        triggerMode: resolvedMode,
      );

      // Disable one-time alarm after triggering
      if (alarm.repeatDays.isEmpty) {
        await updateAlarm(alarm.copyWith(enabled: false));
      }
      break;
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(_alarms.map((a) => a.toMap()).toList());
    await prefs.setString(_keyAlarmsList, encoded);
    await prefs.setString(_keyPrimaryAlarmId, _primaryAlarmId);
    await prefs.setBool(_keyUse24Hour, _use24HourFormat);
  }

  Future<void> setUse24HourFormat(bool value) async {
    _use24HourFormat = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setPrimaryAlarm(String id) async {
    if (!_alarms.any((a) => a.id == id)) return;
    _primaryAlarmId = id;
    await _persist();
    notifyListeners();
  }

  Future<void> addAlarm(ScheduledAlarm alarm, {bool makePrimary = false}) async {
    _alarms = [..._alarms, alarm];
    if (makePrimary || _alarms.length == 1) {
      _primaryAlarmId = alarm.id;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> updateAlarm(ScheduledAlarm updated) async {
    final index = _alarms.indexWhere((a) => a.id == updated.id);
    if (index == -1) {
      await addAlarm(updated, makePrimary: true);
      return;
    }
    final nextList = List<ScheduledAlarm>.from(_alarms);
    nextList[index] = updated;
    _alarms = nextList;
    await _persist();
    notifyListeners();
  }

  Future<void> toggleAlarm(String id, bool enabled) async {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final nextList = List<ScheduledAlarm>.from(_alarms);
    nextList[index] = nextList[index].copyWith(enabled: enabled);
    _alarms = nextList;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteAlarm(String id) async {
    if (_alarms.length <= 1) {
      // Keep at least one alarm slot so Dashboard dial always has a configurable alarm
      _alarms = [_alarms.first.copyWith(enabled: false)];
      _primaryAlarmId = _alarms.first.id;
    } else {
      _alarms = _alarms.where((a) => a.id != id).toList();
      if (!_alarms.any((a) => a.id == _primaryAlarmId)) {
        _primaryAlarmId = _alarms.first.id;
      }
    }
    await _persist();
    notifyListeners();
  }

  Future<void> snoozeFiringAlarm() async {
    final alarm = firingAlarmNotifier.value;
    firingAlarmNotifier.value = null;
    await BatteryService.instance.stopAlarm();

    if (alarm != null) {
      final snoozeAt = DateTime.now().add(Duration(minutes: alarm.snoozeMinutes));
      final snoozeAlarm = ScheduledAlarm(
        id: 'snooze_${DateTime.now().millisecondsSinceEpoch}',
        hour: snoozeAt.hour,
        minute: snoozeAt.minute,
        label: '${alarm.label} (Snooze)',
        enabled: true,
        repeatDays: const [],
        snoozeMinutes: alarm.snoozeMinutes,
      );
      await addAlarm(snoozeAlarm, makePrimary: false);
    }
  }

  void clearFiringAlarm() {
    firingAlarmNotifier.value = null;
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    BatteryService.instance.alarmTriggeredNotifier.removeListener(_syncBatteryAlarmState);
    nowNotifier.dispose();
    firingAlarmNotifier.dispose();
    super.dispose();
  }
}
