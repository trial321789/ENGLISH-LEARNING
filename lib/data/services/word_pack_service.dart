import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_pack.dart';

/// Loads the bundled word pack and tracks the installed pack version.
/// Quarterly/half-yearly/yearly bunches arrive as a newer bundled
/// words_pack.json: on app open a pending update triggers the
/// What's New dialog; the user taps Update (in-app, while the app
/// is open) to apply it — applied version persists locally.
class WordPackService {
  WordPackService._();
  static final WordPackService instance = WordPackService._();

  static const String _appliedKey = 'word_pack_applied_version';
  static const String _shownKey = 'word_pack_shown_version';

  WordPack? _pack;
  String _appliedVersion = '0.0.0';
  String _shownVersion = '0.0.0';

  WordPack? get pack => _pack;
  String get bundledVersion => _pack?.version ?? '0.0.0';
  String get appliedVersion => _appliedVersion;
  bool get isLoaded => _pack != null;
  int get entryCount => _pack?.entries.length ?? 0;

  bool get hasPendingUpdate =>
      isLoaded && WordPack.compareVersions(bundledVersion, _appliedVersion) > 0;

  /// True when a newer pack exists and What's New hasn't been shown
  /// for this version yet (show once on app open).
  bool get shouldShowWhatsNew =>
      hasPendingUpdate &&
      WordPack.compareVersions(bundledVersion, _shownVersion) > 0;

  List<WordPackUpdate> get pendingUpdates =>
      _pack?.updatesAfter(_appliedVersion) ?? const [];

  Future<void> load() async {
    if (_pack != null) return;
    try {
      final raw = await rootBundle.loadString('assets/content/words_pack.json');
      _pack = WordPack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      if (kDebugMode) debugPrint('Word pack load failed: $e');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    _appliedVersion = prefs.getString(_appliedKey) ?? '0.0.0';
    _shownVersion = prefs.getString(_shownKey) ?? '0.0.0';
  }

  /// User taps "Update now": installed := bundled (in-app update).
  Future<void> applyUpdate() async {
    _appliedVersion = bundledVersion;
    _shownVersion = bundledVersion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appliedKey, _appliedVersion);
    await prefs.setString(_shownKey, _shownVersion);
  }

  /// User taps "Later": don't nag again for this version.
  Future<void> markWhatsNewShown() async {
    _shownVersion = bundledVersion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shownKey, _shownVersion);
  }

  /// Deterministic pseudo-random 12 words for a given day
  /// (same day → same 12; different days → different sets).
  List<WordPackEntry> wordsForDay(DateTime date) {
    final p = _pack;
    if (p == null || p.entries.isEmpty) return const [];
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final seed = date.year * 100000 + dayOfYear * 7919 + 4380;
    final rnd = Random(seed);
    final idx = List<int>.generate(p.entries.length, (i) => i)..shuffle(rnd);
    return idx.take(p.entriesPerDay).map((i) => p.entries[i]).toList();
  }

  /// Entry for the [slotInDay]-th notification slot of [date].
  WordPackEntry? entryForSlot(DateTime date, int slotInDay) {
    final words = wordsForDay(date);
    if (words.isEmpty) return null;
    return words[slotInDay % words.length];
  }

  List<WordPackEntry> search(String query, {int limit = 80}) {
    final p = _pack;
    if (p == null) return const [];
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return p.entries
        .where((e) =>
            e.word.toLowerCase().contains(q) ||
            e.tamil.contains(q) ||
            e.synonym.toLowerCase().contains(q) ||
            e.antonym.toLowerCase().contains(q))
        .take(limit)
        .toList();
  }
}
