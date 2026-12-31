import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/content_repository.dart';
import 'data/services/progress_service.dart';
import 'data/services/settings_service.dart';
import 'data/services/word_notification_service.dart';
import 'data/services/home_widget_service.dart';
import 'data/services/word_pack_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final progressService = ProgressService();
  await progressService.init();

  // Word notifications: load settings + (re)schedule. Never block
  // startup on plugin failures.
  try {
    await WordPackService.instance.load();
    await SettingsService.instance.init();
    await WordNotificationService.instance.init();
    unawaitedSafe(WordNotificationService.instance.reschedule());
    unawaitedSafe(HomeWidgetService.instance.updateTodayWords());
  } catch (e) {
    if (kDebugMode) debugPrint('Notification setup skipped: $e');
  }

  runApp(
    EnglishReelsApp(
      contentRepository: ContentRepository(),
      progressService: progressService,
    ),
  );
}

/// Fire-and-forget without importing dart:async unawaited in main.
void unawaitedSafe(Future<void> future) {
  future.then((_) {}, onError: (Object e) {
    if (kDebugMode) debugPrint('reschedule failed: $e');
  });
}
