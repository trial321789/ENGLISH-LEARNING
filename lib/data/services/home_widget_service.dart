import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'word_pack_service.dart';

/// 🏠 Home-screen widget data: today's 12 words (first 5 shown).
/// Long-press home screen → Widgets → English Reels → Today's Words.
class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  static const String androidName = 'WordWidgetProvider';
  static const String qualifiedAndroidName =
      'com.englishreels.english_reels.WordWidgetProvider';

  Future<void> updateTodayWords() async {
    try {
      final svc = WordPackService.instance;
      if (!svc.isLoaded) await svc.load();
      final words = svc.wordsForDay(DateTime.now());
      if (words.isEmpty) return;
      final lines = words
          .take(5)
          .map((e) => '• ${e.word} — ${e.tamil}')
          .join('\n');
      await HomeWidget.saveWidgetData<String>(
          'headline', '📚 Today\'s 12 words');
      await HomeWidget.saveWidgetData<String>('lines', lines);
      await HomeWidget.updateWidget(
        androidName: androidName,
        qualifiedAndroidName: qualifiedAndroidName,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Home widget update failed: $e');
    }
  }
}
