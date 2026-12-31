import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Progress backup/restore (phone change shouldn't lose progress).
/// Export = all app SharedPreferences keys as one JSON string
/// (copy/paste). Import = validate + write keys back by type.
class ProgressBackupService {
  ProgressBackupService._();
  static final ProgressBackupService instance = ProgressBackupService._();

  /// Keys owned by this app in SharedPreferences.
  static const List<String> _keys = [
    'xp', 'streak', 'last_active', 'completed_days', 'day_scores',
    'unlocked_rewards', 'premium',
    'wrong_question_ids',
    'notif_enabled', 'notif_interval_hours', 'notif_start_hour',
    'notif_end_hour', 'text_scale',
    'word_pack_applied_version', 'word_pack_shown_version',
    'tour_seen_v1',
  ];

  Future<String> exportJson() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{
      'app': 'english_reels',
      'backupVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'values': <String, dynamic>{
        for (final k in _keys)
          if (prefs.getKeys().contains(k)) k: prefs.get(k),
      },
    };
    return jsonEncode(data);
  }

  /// Returns true on success. Throws FormatException on bad input.
  Future<bool> importJson(String raw) async {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    if (decoded['app'] != 'english_reels') {
      throw const FormatException('Not an English Reels backup');
    }
    final values = decoded['values'];
    if (values is! Map) {
      throw const FormatException('Backup has no values');
    }
    final prefs = await SharedPreferences.getInstance();
    for (final entry in values.entries) {
      if (!_keys.contains(entry.key)) continue;
      final v = entry.value;
      if (v is bool) {
        await prefs.setBool(entry.key, v);
      } else if (v is int) {
        await prefs.setInt(entry.key, v);
      } else if (v is double) {
        await prefs.setDouble(entry.key, v);
      } else if (v is String) {
        await prefs.setString(entry.key, v);
      } else if (v is List) {
        await prefs.setStringList(
            entry.key, v.map((e) => e.toString()).toList());
      }
    }
    return true;
  }
}
