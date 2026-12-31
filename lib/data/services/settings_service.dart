import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Notification word-delivery settings.
/// Frequency: hourly (min gap 1h) up to daily. Window defaults
/// 7 AM–7 PM → hourly = max 12 words/day (7,8,…,18).
class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const String _enabledKey = 'notif_enabled';
  static const String _intervalKey = 'notif_interval_hours';
  static const String _startKey = 'notif_start_hour';
  static const String _endKey = 'notif_end_hour';
  static const String _textScaleKey = 'text_scale';

  bool enabled = false;

  /// UI text scale (Settings → Font size). Notifier rebuilds MaterialApp.
  final ValueNotifier<double> textScaleNotifier = ValueNotifier<double>(1.0);
  double get textScale => textScaleNotifier.value;
  set textScale(double v) => textScaleNotifier.value = v;

  /// 1 = hourly, 2, 4, 24 = daily once. Min gap is 1 hour.
  int intervalHours = 1;
  int startHour = 7;
  int endHour = 19;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    enabled = prefs.getBool(_enabledKey) ?? false;
    intervalHours = prefs.getInt(_intervalKey) ?? 1;
    startHour = prefs.getInt(_startKey) ?? 7;
    endHour = prefs.getInt(_endKey) ?? 19;
    textScaleNotifier.value = prefs.getDouble(_textScaleKey) ?? 1.0;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    await prefs.setInt(_intervalKey, intervalHours);
    await prefs.setInt(_startKey, startHour);
    await prefs.setInt(_endKey, endHour);
    await prefs.setDouble(_textScaleKey, textScale);
  }

  /// Max words delivered per day inside the window.
  int get maxPerDay {
    if (!enabled) return 0;
    if (intervalHours >= 24) return 1;
    final span = (endHour - startHour).clamp(0, 24);
    return (span / intervalHours).ceil().clamp(0, 24);
  }

  String get summary {
    if (!enabled) return 'Off';
    if (intervalHours >= 24) {
      return 'Once a day at ${_fmtHour(startHour)}';
    }
    final gap = intervalHours == 1
        ? 'every hour'
        : 'every $intervalHours hours';
    return '$gap · ${_fmtHour(startHour)}–${_fmtHour(endHour)} · up to $maxPerDay/day';
  }

  static String _fmtHour(int h) {
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hh = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$hh $suffix';
  }

  /// Pure slot calculator (unit-testable, no plugin):
  /// next [daysAhead] days of delivery times after [now].
  static List<DateTime> notificationSlots({
    required DateTime now,
    required bool enabled,
    required int intervalHours,
    required int startHour,
    required int endHour,
    int daysAhead = 7,
    int cap = 120,
  }) {
    if (!enabled || intervalHours <= 0) return const [];
    final slots = <DateTime>[];
    final today = DateTime(now.year, now.month, now.day);
    for (var d = 0; d < daysAhead && slots.length < cap; d++) {
      final day = today.add(Duration(days: d));
      if (intervalHours >= 24) {
        final t = DateTime(day.year, day.month, day.day, startHour);
        if (t.isAfter(now)) slots.add(t);
      } else {
        for (var h = startHour; h < endHour; h += intervalHours) {
          if (h < 0 || h > 23) continue;
          final t = DateTime(day.year, day.month, day.day, h);
          if (t.isAfter(now)) slots.add(t);
          if (slots.length >= cap) break;
        }
      }
    }
    return slots;
  }

  List<DateTime> upcomingSlots(DateTime now) => notificationSlots(
        now: now,
        enabled: enabled,
        intervalHours: intervalHours,
        startHour: startHour,
        endHour: endHour,
      );
}
