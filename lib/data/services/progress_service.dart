import 'package:shared_preferences/shared_preferences.dart';

/// Persists XP, streak and completed days locally.
class ProgressService {
  static const String _xpKey = 'xp';
  static const String _streakKey = 'streak';
  static const String _lastActiveKey = 'last_active';
  static const String _completedDaysKey = 'completed_days';

  SharedPreferences? _prefs;

  int _xp = 0;
  int _streak = 0;
  final Set<String> _completedDays = <String>{};

  int get xp => _xp;
  int get streak => _streak;
  Set<String> get completedDays => Set.unmodifiable(_completedDays);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _xp = _prefs?.getInt(_xpKey) ?? 0;
    _streak = _prefs?.getInt(_streakKey) ?? 0;
    _completedDays.addAll(_prefs?.getStringList(_completedDaysKey) ?? const []);
    _updateStreak();
  }

  bool isDayCompleted(int week, int day) =>
      _completedDays.contains('w${week}d$day');

  Future<void> completeDay({required int week, required int day}) async {
    _completedDays.add('w${week}d$day');
    await _save();
  }

  Future<void> addXp(int amount) async {
    _xp += amount;
    await _save();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastRaw = _prefs?.getString(_lastActiveKey);

    if (lastRaw != null) {
      final last = DateTime.parse(lastRaw);
      final difference = today.difference(last).inDays;
      if (difference == 1) {
        _streak += 1;
      } else if (difference > 1) {
        _streak = 1;
      }
      // difference == 0: same day, keep the streak as it is.
    } else {
      _streak = 1;
    }

    _prefs?.setString(_lastActiveKey, today.toIso8601String());
    _prefs?.setInt(_streakKey, _streak);
  }

  Future<void> _save() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setInt(_xpKey, _xp);
    await prefs.setInt(_streakKey, _streak);
    await prefs.setStringList(_completedDaysKey, _completedDays.toList());
  }
}
