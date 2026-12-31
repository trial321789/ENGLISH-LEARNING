import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzData;
import 'package:timezone/timezone.dart' as tz;

import '../dictionary_words.dart';
import 'settings_service.dart';

/// Schedules dictionary-word notifications (word + Tamil meaning +
/// synonyms/antonyms + brief) per [SettingsService].
/// Never throws into app startup — failures are swallowed/logged.
class WordNotificationService {
  WordNotificationService._();
  static final WordNotificationService instance = WordNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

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
          if (kDebugMode) {
            debugPrint('Word notification tapped: ${response.payload}');
          }
        },
      );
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

  /// Cancels everything and re-schedules from current settings.
  Future<void> reschedule() async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      final settings = SettingsService.instance;
      final slots = settings.upcomingSlots(DateTime.now());
      for (var i = 0; i < slots.length; i++) {
        final word =
            dictionaryWords[(DateTime.now().day + i) % dictionaryWords.length];
        await _plugin.zonedSchedule(
          id: 1000 + i,
          title: '📚 ${word.word} — word of the day',
          body: _bodyFor(word),
          scheduledDate: tz.TZDateTime.from(slots[i], tz.local),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: word.word,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Reschedule notifications failed: $e');
    }
  }

  /// Immediate sample notification (Settings → "Send test").
  Future<void> showTest() async {
    if (!_ready) await init();
    if (!_ready) return;
    final word = dictionaryWords.first;
    try {
      await _plugin.show(
        id: 42,
        title: '📚 ${word.word} — word of the day',
        body: _bodyFor(word),
        notificationDetails: _details(),
        payload: word.word,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Test notification failed: $e');
    }
  }
}
