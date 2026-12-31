import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzData;
import 'package:timezone/timezone.dart' as tz;

import '../dictionary_words.dart';
import '../models/word_pack.dart';
import 'settings_service.dart';
import 'word_pack_service.dart';

/// Schedules dictionary-word notifications (word + Tamil meaning +
/// synonyms/antonyms + brief) per [SettingsService].
/// Never throws into app startup — failures are swallowed/logged.
class WordNotificationService {
  WordNotificationService._();
  static final WordNotificationService instance = WordNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Word tapped in a notification (payload). The feed screen listens
  /// and opens that word's dictionary detail.
  final ValueNotifier<String?> pendingWord = ValueNotifier<String?>(null);

  static const String _channelId = 'english_word_of_day';
  static const String _channelName = 'Word of the Day';

  Future<void> init() async {
    if (_ready) return;
    try {
      tzData.initializeTimeZones();
      final timeZoneName =
          (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            pendingWord.value = payload;
          }
        },
      );
      // App was cold-launched by tapping a notification.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final payload = launch?.notificationResponse?.payload;
      if (launch?.didNotificationLaunchApp == true &&
          payload != null &&
          payload.isNotEmpty) {
        pendingWord.value = payload;
      }
      _ready = true;
    } catch (e) {
      if (kDebugMode) debugPrint('Notifications init failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    try {
      final android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('Notification permission failed: $e');
      return false;
    }
  }

  NotificationDetails _details() => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'English words with Tamil meaning',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

  String _bodyFor(DictWord w) {
    final parts = <String>[
      w.tamil,
      if (w.synonyms.isNotEmpty) 'Syn: ${w.synonyms.join(', ')}',
      if (w.antonyms.isNotEmpty) 'Ant: ${w.antonyms.join(', ')}',
      w.brief,
    ];
    var body = parts.join(' · ');
    if (body.length > 180) body = '${body.substring(0, 177)}…';
    return body;
  }

  String _bodyForEntry(WordPackEntry e) {
    var body =
        '${e.tamil} · Syn: ${e.synonym} · Ant: ${e.antonym} · ${e.brief}';
    if (body.length > 180) body = '${body.substring(0, 177)}…';
    return body;
  }

  /// Cancels everything and re-schedules from current settings.
  /// Words are drawn randomly (by usage slot) from the 4,380-entry
  /// word pack: the k-th slot of a day shows that day's k-th word.
  Future<void> reschedule() async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      final packSvc = WordPackService.instance;
      if (!packSvc.isLoaded) await packSvc.load();
      await _plugin.cancelAll();
      final settings = SettingsService.instance;
      final slots = settings.upcomingSlots(DateTime.now());
      final byDay = <String, int>{};
      for (var i = 0; i < slots.length; i++) {
        final slot = slots[i];
        final dayKey = '${slot.year}-${slot.month}-${slot.day}';
        final slotInDay = byDay[dayKey] ?? 0;
        byDay[dayKey] = slotInDay + 1;
        final entry = packSvc.isLoaded
            ? packSvc.entryForSlot(slot, slotInDay)
            : null;
        final String title;
        final String body;
        final String payload;
        if (entry != null) {
          title = '📚 ${entry.word} — word of the day';
          body = _bodyForEntry(entry);
          payload = entry.word;
        } else {
          final word = dictionaryWords[
              (DateTime.now().day + i) % dictionaryWords.length];
          title = '📚 ${word.word} — word of the day';
          body = _bodyFor(word);
          payload = word.word;
        }
        await _plugin.zonedSchedule(
          id: 1000 + i,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(slot, tz.local),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Reschedule notifications failed: $e');
    }
  }

  /// Immediate sample notification (Settings → "Send test").
  /// Uses today's first pack word when available.
  Future<void> showTest() async {
    if (!_ready) await init();
    if (!_ready) return;
    final packSvc = WordPackService.instance;
    if (!packSvc.isLoaded) await packSvc.load();
    final entry = packSvc.isLoaded
        ? packSvc.entryForSlot(DateTime.now(), 0)
        : null;
    try {
      if (entry != null) {
        await _plugin.show(
          id: 42,
          title: '📚 ${entry.word} — word of the day',
          body: _bodyForEntry(entry),
          notificationDetails: _details(),
          payload: entry.word,
        );
      } else {
        final word = dictionaryWords.first;
        await _plugin.show(
          id: 42,
          title: '📚 ${word.word} — word of the day',
          body: _bodyFor(word),
          notificationDetails: _details(),
          payload: word.word,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Test notification failed: $e');
    }
  }
}
