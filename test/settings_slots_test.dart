import 'package:english_reels/data/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hourly 7-19 gives max 12 slots/day, min gap 1 hour', () {
    final now = DateTime(2026, 1, 5, 6, 0); // Monday 6 AM
    final slots = SettingsService.notificationSlots(
      now: now,
      enabled: true,
      intervalHours: 1,
      startHour: 7,
      endHour: 19,
      daysAhead: 1,
    );
    expect(slots.length, 12);
    expect(slots.first.hour, 7);
    expect(slots.last.hour, 18);
    for (var i = 1; i < slots.length; i++) {
      expect(slots[i].difference(slots[i - 1]).inHours, 1);
    }
  });

  test('every 2 hours in window, daily once, and off', () {
    final now = DateTime(2026, 1, 5, 6, 0);
    final every2 = SettingsService.notificationSlots(
      now: now, enabled: true, intervalHours: 2, startHour: 7, endHour: 19, daysAhead: 1);
    expect(every2.map((s) => s.hour), [7, 9, 11, 13, 15, 17]);

    final daily = SettingsService.notificationSlots(
      now: now, enabled: true, intervalHours: 24, startHour: 8, endHour: 19, daysAhead: 3);
    expect(daily.length, 3);
    expect(daily.every((s) => s.hour == 8), isTrue);

    expect(
      SettingsService.notificationSlots(
          now: now, enabled: false, intervalHours: 1, startHour: 7, endHour: 19),
      isEmpty,
    );
    // Slots in the past today are skipped.
    final afternoon = SettingsService.notificationSlots(
      now: DateTime(2026, 1, 5, 15, 30),
      enabled: true, intervalHours: 1, startHour: 7, endHour: 19, daysAhead: 1);
    expect(afternoon.map((s) => s.hour), [16, 17, 18]);
  });
}
