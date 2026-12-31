import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_pack.dart';

/// Word-pack loader with remote quarterly updates.
///
/// - Bundled pack (assets/content/words_pack.json) always works offline.
/// - On app open / Settings "Check for updates", the newest pack JSON is
///   fetched from the project repo (raw GitHub URL below) and cached on
///   device. A newer version = pending quarterly bunch: the user taps
///   Update inside the app (What's New dialog) to apply it — no new APK
///   needed. Publishing a bunch = push a new words_pack.json to the repo.
class WordPackService {
  WordPackService._();
  static final WordPackService instance = WordPackService._();

  static const String remotePackUrl =
      'https://raw.githubusercontent.com/trial321789/ENGLISH-LEARNING/main/assets/content/words_pack.json';

  static const String _appliedKey = 'word_pack_applied_version';
  static const String _shownKey = 'word_pack_shown_version';
  static const String _cacheFileName = 'words_pack_remote.json';

  WordPack? _bundledPack;
  WordPack? _remotePack; // cached download, may be newer than bundled
  String _appliedVersion = '0.0.0';
  String _shownVersion = '0.0.0';

  WordPack? get bundledPack => _bundledPack;
  WordPack? get remotePack => _remotePack;

  /// Pack currently in use (the applied version).
  WordPack? get pack {
    final r = _remotePack;
    if (r != null &&
        WordPack.compareVersions(r.version, _appliedVersion) == 0) {
      return r;
    }
    return _bundledPack;
  }

  /// Newest pack available (bundled or downloaded remote).
  WordPack? get newestPack {
    final b = _bundledPack;
    final r = _remotePack;
    if (b == null) return r;
    if (r == null) return b;
    return WordPack.compareVersions(r.version, b.version) > 0 ? r : b;
  }

  String get bundledVersion => _bundledPack?.version ?? '0.0.0';
  String get newestVersion => newestPack?.version ?? '0.0.0';
  String get appliedVersion => _appliedVersion;
  bool get isLoaded => _bundledPack != null;
  int get entryCount => pack?.entries.length ?? 0;
  int get newestEntryCount => newestPack?.entries.length ?? 0;

  bool get hasPendingUpdate =>
      newestPack != null &&
      WordPack.compareVersions(newestVersion, _appliedVersion) > 0;

  bool get shouldShowWhatsNew =>
      hasPendingUpdate &&
      WordPack.compareVersions(newestVersion, _shownVersion) > 0;

  List<WordPackUpdate> get pendingUpdates =>
      newestPack?.updatesAfter(_appliedVersion) ?? const [];

  Future<File?> _cacheFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/$_cacheFileName');
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    if (_bundledPack != null) return;
    try {
      final raw =
          await rootBundle.loadString('assets/content/words_pack.json');
      _bundledPack =
          WordPack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      if (kDebugMode) debugPrint('Bundled word pack load failed: $e');
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      _appliedVersion = prefs.getString(_appliedKey) ?? '0.0.0';
      _shownVersion = prefs.getString(_shownKey) ?? '0.0.0';
      final file = await _cacheFile();
      if (file != null && await file.exists()) {
        final cached = await file.readAsString();
        _remotePack =
            WordPack.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Word pack cache load failed: $e');
    }
  }

  /// Fetches the newest pack from the repo. Returns true if a newer
  /// (or any) remote pack is now cached. Silently keeps the bundled
  /// pack offline / on any error.
  Future<bool> checkForRemoteUpdate() async {
    if (!isLoaded) await load();
    try {
      final response = await http
          .get(Uri.parse(remotePackUrl))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return false;
      final remote =
          WordPack.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      final known = _remotePack?.version ?? '0.0.0';
      if (WordPack.compareVersions(remote.version, known) <= 0 &&
          WordPack.compareVersions(remote.version, bundledVersion) <= 0) {
        return false;
      }
      _remotePack = remote;
      final file = await _cacheFile();
      if (file != null) await file.writeAsString(response.body);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Remote word pack check failed: $e');
      return false;
    }
  }

  /// User taps "Update now" (in-app): installed := newest available.
  Future<void> applyUpdate() async {
    _appliedVersion = newestVersion;
    _shownVersion = newestVersion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appliedKey, _appliedVersion);
    await prefs.setString(_shownKey, _shownVersion);
  }

  Future<void> markWhatsNewShown() async {
    _shownVersion = newestVersion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shownKey, _shownVersion);
  }

  /// Rough lemma of a headword for same-day dedupe: strips usage-phrase
  /// tails and common inflection suffixes (run/runs/ran-forms collapse).
  static String lemmaOf(String word) {
    var w = word.trim().toLowerCase();
    for (final tail in [' every day', ' tomorrow', ' now', ' today']) {
      if (w.endsWith(tail)) w = w.substring(0, w.length - tail.length);
    }
    if (w.startsWith('a ') || w.startsWith('an ') || w.startsWith('the ')) {
      w = w.substring(w.indexOf(' ') + 1);
    }
    for (final suf in ['ingly', 'edly', 'ing', 'edly', 'ies', 'ied', 'est', 'er', 'ly', 'es', 'ed', 's']) {
      if (w.length > suf.length + 2 && w.endsWith(suf)) {
        w = w.substring(0, w.length - suf.length);
        if (suf == 'ies' || suf == 'ied') w = '${w}y';
        break;
      }
    }
    return w.trim();
  }

  List<WordPackEntry> wordsForDay(DateTime date) {
    final p = pack;
    if (p == null || p.entries.isEmpty) return const [];
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final seed = date.year * 100000 + dayOfYear * 7919 + 4380;
    final rnd = Random(seed);
    final idx = List<int>.generate(p.entries.length, (i) => i)..shuffle(rnd);
    final seenLemmas = <String>{};
    final out = <WordPackEntry>[];
    for (final i in idx) {
      final e = p.entries[i];
      if (!seenLemmas.add(lemmaOf(e.word))) continue;
      out.add(e);
      if (out.length >= p.entriesPerDay) break;
    }
    return out;
  }

  WordPackEntry? entryForSlot(DateTime date, int slotInDay) {
    final words = wordsForDay(date);
    if (words.isEmpty) return null;
    return words[slotInDay % words.length];
  }

  List<WordPackEntry> search(String query, {int limit = 80}) {
    final p = pack;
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

  /// Exact word lookup (notification tap → dictionary detail).
  WordPackEntry? findByWord(String word) {
    final p = pack;
    if (p == null) return null;
    final w = word.trim().toLowerCase();
    for (final e in p.entries) {
      if (e.word.toLowerCase() == w) return e;
    }
    return null;
  }
}
