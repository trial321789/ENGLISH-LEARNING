import 'package:shared_preferences/shared_preferences.dart';

import '../week_catalog.dart';

/// Persists XP, streak and completed days locally.
class ProgressService {
  static const String _xpKey = 'xp';
  static const String _streakKey = 'streak';
  static const String _lastActiveKey = 'last_active';
  static const String _completedDaysKey = 'completed_days';
  static const String _dayScoresKey = 'day_scores';
  static const String _unlockedRewardsKey = 'unlocked_rewards';
  static const String _premiumKey = 'premium';
  static const String _wrongIdsKey = 'wrong_question_ids';

  /// A day unlocks the next day only when the free test set scores
  /// strictly above this percentage (70 → need 71%+, i.e. 8/10).
  static const int passThreshold = 70;

  SharedPreferences? _prefs;

  int _xp = 0;
  int _streak = 0;
  final Set<String> _completedDays = <String>{};
  final Map<String, int> _dayScores = <String, int>{};
  final Set<String> _unlockedRewards = <String>{};
  final Set<String> _wrongIds = <String>{};

  int get xp => _xp;
  int get streak => _streak;
  Set<String> get completedDays => Set.unmodifiable(_completedDays);
  Map<String, int> get dayScores => Map.unmodifiable(_dayScores);
  Set<String> get unlockedRewards => Set.unmodifiable(_unlockedRewards);

  /// Mistake notebook: ids of questions answered wrong (spaced revision).
  Set<String> get wrongIds => Set.unmodifiable(_wrongIds);
  int get wrongCount => _wrongIds.length;

  Future<void> recordWrong(String reelId) async {
    if (_wrongIds.add(reelId)) await _save();
  }

  Future<void> clearWrong(String reelId) async {
    if (_wrongIds.remove(reelId)) await _save();
  }

  int dayScore(int week, int day) => _dayScores['w${week}d$day'] ?? 0;
  bool passedDay(int week, int day) =>
      dayScore(week, day) > passThreshold;
  bool isRewardUnlocked(String key) => _unlockedRewards.contains(key);

  bool _premium = false;

  /// Purchase unlock (placeholder until Play Billing is wired).
  bool get premium => _premium;

  Future<void> setPremium(bool value) async {
    _premium = value;
    await _save();
  }

  bool isWeekCompleted(int week) {
    final info = weekInfoOf(week);
    if (info == null) return false;
    return info.days.every((d) => passedDay(week, d.day));
  }

  /// Weeks start locked (2,3,4). Unlock one-by-one by completing the
  /// previous week, via rewarded-ad placeholder, or via purchase.
  bool isWeekUnlocked(int week) {
    if (week <= 1 || _premium) return true;
    if (isRewardUnlocked('week:$week')) return true;
    return isWeekCompleted(week - 1);
  }

  /// Days unlock sequentially: pass previous day (>70%) to open next.
  bool isDayUnlocked(int week, int day) {
    if (_premium || !isWeekUnlocked(week)) return _premium;
    final info = weekInfoOf(week);
    if (info == null) return false;
    final idx = info.days.indexWhere((d) => d.day == day);
    if (idx <= 0) return true;
    return passedDay(week, info.days[idx - 1].day);
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _xp = _prefs?.getInt(_xpKey) ?? 0;
    _streak = _prefs?.getInt(_streakKey) ?? 0;
    _completedDays.addAll(_prefs?.getStringList(_completedDaysKey) ?? const []);
    _unlockedRewards
        .addAll(_prefs?.getStringList(_unlockedRewardsKey) ?? const []);
    _premium = _prefs?.getBool(_premiumKey) ?? false;
    _wrongIds.addAll(_prefs?.getStringList(_wrongIdsKey) ?? const []);
    for (final entry
        in _prefs?.getStringList(_dayScoresKey) ?? const <String>[]) {
      final sep = entry.lastIndexOf('=');
      if (sep > 0) {
        _dayScores[entry.substring(0, sep)] =
            int.tryParse(entry.substring(sep + 1)) ?? 0;
      }
    }
    _updateStreak();
  }

  bool isDayCompleted(int week, int day) =>
      _completedDays.contains('w${week}d$day');

  /// Records the free-set score % for a day; passing (>70) completes it.
  Future<void> recordDayResult({
    required int week,
    required int day,
    required int scorePercent,
  }) async {
    final key = 'w${week}d$day';
    if (scorePercent > (_dayScores[key] ?? 0)) {
      _dayScores[key] = scorePercent;
    }
    if (passedDay(week, day)) _completedDays.add(key);
    await _save();
  }

  Future<void> completeDay({required int week, required int day}) async {
    _completedDays.add('w${week}d$day');
    await _save();
  }

  /// Unlocks a rewarded-ad-gated item (test set / bonus / hint clue).
  Future<void> unlockReward(String key) async {
    _unlockedRewards.add(key);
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
    await prefs.setStringList(
      _dayScoresKey,
      _dayScores.entries.map((e) => '${e.key}=${e.value}').toList(),
    );
    await prefs.setStringList(
        _unlockedRewardsKey, _unlockedRewards.toList());
    await prefs.setBool(_premiumKey, _premium);
    await prefs.setStringList(_wrongIdsKey, _wrongIds.toList());
  }
}
