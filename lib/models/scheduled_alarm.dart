import 'dart:convert';

class ScheduledAlarm {
  final String id;
  final int hour; // 0-23
  final int minute; // 0-59
  final String label;
  final bool enabled;
  final List<int> repeatDays; // DateTime.weekday: 1=Mon .. 7=Sun
  final int snoozeMinutes;

  const ScheduledAlarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = 'Smart Charge Alarm',
    this.enabled = true,
    this.repeatDays = const [1, 2, 3, 4, 5],
    this.snoozeMinutes = 5,
  });

  static const ScheduledAlarm defaultAlarm = ScheduledAlarm(
    id: 'default_morning_alarm',
    hour: 7,
    minute: 0,
    label: 'Wake Up Alarm',
    enabled: true,
    repeatDays: [1, 2, 3, 4, 5],
    snoozeMinutes: 5,
  );

  static const List<String> weekdayShortNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  ScheduledAlarm copyWith({
    String? id,
    int? hour,
    int? minute,
    String? label,
    bool? enabled,
    List<int>? repeatDays,
    int? snoozeMinutes,
  }) {
    return ScheduledAlarm(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      repeatDays: repeatDays ?? List<int>.from(this.repeatDays),
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }

  /// Returns `(formattedTime, period)` e.g. `('07:00', 'AM')` or `('07:00', '')` in 24h mode.
  (String, String) formattedParts({bool use24Hour = false}) {
    final m = minute.toString().padLeft(2, '0');
    if (use24Hour) {
      return ('${hour.toString().padLeft(2, '0')}:$m', '');
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return ('${hour12.toString().padLeft(2, '0')}:$m', period);
  }

  String formattedTime({bool use24Hour = false}) {
    final parts = formattedParts(use24Hour: use24Hour);
    if (parts.$2.isEmpty) return parts.$1;
    return '${parts.$1} ${parts.$2}';
  }

  String get formattedRepeatDays {
    if (repeatDays.isEmpty) return 'Once';
    final sorted = List<int>.from(repeatDays)..sort();
    final unique = sorted.where((d) => d >= 1 && d <= 7).toSet().toList();
    if (unique.isEmpty) return 'Once';
    if (unique.length == 7) return 'Every day';
    return unique.map((d) => weekdayShortNames[d - 1]).join(' • ');
  }

  /// Angle sweep fraction on a 12-hour analog ring (`0.0..1.0`).
  double get dialFraction12h {
    final h12 = hour % 12;
    final frac = (h12 + (minute / 60.0)) / 12.0;
    return frac == 0.0 ? 1.0 : frac;
  }

  DateTime nextTriggerDateTime(DateTime now) {
    final todayCandidate = DateTime(now.year, now.month, now.day, hour, minute);
    if (repeatDays.isEmpty) {
      if (todayCandidate.isAfter(now)) {
        return todayCandidate;
      }
      return todayCandidate.add(const Duration(days: 1));
    }

    for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
      final candidate = todayCandidate.add(Duration(days: dayOffset));
      if (repeatDays.contains(candidate.weekday) && candidate.isAfter(now)) {
        return candidate;
      }
    }
    return todayCandidate.add(const Duration(days: 1));
  }

  String timeUntilNextString(DateTime now) {
    final diff = nextTriggerDateTime(now).difference(now);
    final totalMinutes = diff.inMinutes < 0 ? 0 : diff.inMinutes;
    final days = totalMinutes ~/ (24 * 60);
    final hours = (totalMinutes % (24 * 60)) ~/ 60;
    final minutes = totalMinutes % 60;
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    }
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m';
    }
    return 'Less than 1m';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hour': hour,
      'minute': minute,
      'label': label,
      'enabled': enabled,
      'repeatDays': repeatDays,
      'snoozeMinutes': snoozeMinutes,
    };
  }

  factory ScheduledAlarm.fromMap(Map<String, dynamic> map) {
    final rawDays = map['repeatDays'];
    final days = <int>[];
    if (rawDays is List) {
      for (final item in rawDays) {
        if (item is int && item >= 1 && item <= 7) {
          days.add(item);
        } else if (item is num && item.toInt() >= 1 && item.toInt() <= 7) {
          days.add(item.toInt());
        }
      }
    }
    return ScheduledAlarm(
      id: (map['id'] as String?) ?? 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      hour: ((map['hour'] as num?)?.toInt() ?? 7).clamp(0, 23),
      minute: ((map['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      label: (map['label'] as String?) ?? 'Wake Up Alarm',
      enabled: (map['enabled'] as bool?) ?? true,
      repeatDays: rawDays is List ? days : const [1, 2, 3, 4, 5],
      snoozeMinutes: ((map['snoozeMinutes'] as num?)?.toInt() ?? 5).clamp(1, 30),
    );
  }

  String toJson() => json.encode(toMap());

  factory ScheduledAlarm.fromJson(String source) =>
      ScheduledAlarm.fromMap(json.decode(source) as Map<String, dynamic>);
}
