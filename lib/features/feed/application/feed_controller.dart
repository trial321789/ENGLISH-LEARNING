import 'package:flutter/foundation.dart';

import '../../../data/models/day.dart';
import '../../../data/models/reel.dart';
import '../../../data/models/week.dart';
import '../../../data/services/progress_service.dart';

/// Drives the scroll feed for one day: answers, XP, score% over the
/// *free* test set (Set 1), >70% pass gate, rewarded-ad unlocks.
class FeedController extends ChangeNotifier {
  FeedController({
    required this.week,
    required this.progressService,
    this.premium = false,
    this.dayNumber = 1,
    this.testOut = false,
  }) {
    if (testOut) {
      // Placement test-out: hook + free Set 1 + result only.
      for (final r in day.reels) {
        if (r.type == ReelType.hook ||
            (r.isQuestion && r.testSet == 1) ||
            r.type == ReelType.result) {
          _reels.add(r);
        }
      }
    } else {
      _reels.addAll(day.reels);
    }
  }

  final Week week;
  final ProgressService progressService;
  final bool premium;

  /// Which day's deck is loaded (1-based). Do NOT default to first day
  /// blindly when a specific day is requested.
  final int dayNumber;

  /// Test-out mode: only the free Set 1 decides unlocks.
  final bool testOut;

  final List<Reel> _reels = <Reel>[];
  final Map<String, bool> _answers = <String, bool>{};
  int _index = 0;
  int _sessionXp = 0;
  bool _resultRecorded = false;

  LessonDay get day {
    for (final d in week.days) {
      if (d.day == dayNumber) return d;
    }
    return week.days.isNotEmpty ? week.days.first : const LessonDay(day: 1, title: 'Day 1', reels: []);
  }

  List<Reel> get reels => _reels;
  int get currentIndex => _index;
  Reel get currentReel =>
      _reels.isEmpty ? Reel.paywall() : _reels[_index.clamp(0, _reels.length - 1)];
  int get sessionXp => _sessionXp;
  int get answeredCount => _answers.length;
  int get correctCount => _answers.values.where((c) => c).length;

  /// Free test set questions (Set 1) — this is what decides >70%.
  List<Reel> get freeSetQuestions =>
      _reels.where((r) => r.isQuestion && r.testSet == 1).toList();

  int get freeAnswered => freeSetQuestions
      .where((r) => _answers.containsKey(r.id))
      .length;
  int get freeCorrect => freeSetQuestions
      .where((r) => _answers[r.id] ?? false)
      .length;

  /// Score % over the free set only (ad sets 2/3 are practice/rotation).
  int get scorePercent {
    final total = freeSetQuestions.length;
    if (total == 0) return 0;
    return (freeCorrect / total * 100).round();
  }

  bool get passed => scorePercent > ProgressService.passThreshold;

  double get progress =>
      _reels.isEmpty ? 0 : (_index + 1) / _reels.length;

  bool isAnswered(String reelId) => _answers.containsKey(reelId);
  bool wasCorrect(String reelId) => _answers[reelId] ?? false;

  /// Locked = needs rewarded ad (test set 2/3, bonus examples, clue).
  bool isLocked(Reel reel) {
    if (premium) return false;
    if (!reel.locked && reel.rewardKey == null) return false;
    final key = reel.rewardKey ?? reel.id;
    return !progressService.isRewardUnlocked(key);
  }

  bool isHintUnlocked(String reelId) =>
      premium || progressService.isRewardUnlocked('hint:$reelId');

  Future<void> unlockReward(String key) async {
    await progressService.unlockReward(key);
    notifyListeners();
  }

  void onPageChanged(int index) {
    if (index < 0 || index >= _reels.length) return;
    _index = index;
    maybeRecordResult();
    notifyListeners();
  }

  void maybeRecordResult() {
    if (_resultRecorded) return;
    if (_reels.isEmpty) return;
    if (_reels[_index].type != ReelType.result) return;
    // Score may still grow if the user scrolls back — record best so far
    // and re-record whenever they return to the result card.
    progressService.recordDayResult(
      week: week.week,
      day: day.day,
      scorePercent: scorePercent,
    );
    _resultRecorded = true;
  }

  void submitAnswer(Reel reel, {required bool correct}) {
    if (isAnswered(reel.id)) return;
    _answers[reel.id] = correct;
    // Mistake notebook: wrong → saved for revision; right → cleared.
    if (correct) {
      progressService.clearWrong(reel.id);
    } else {
      progressService.recordWrong(reel.id);
    }
    if (correct) {
      _sessionXp += reel.xp;
      progressService.addXp(reel.xp);
    }
    if (reel.testSet == 1 && freeAnswered == freeSetQuestions.length) {
      progressService.recordDayResult(
        week: week.week,
        day: day.day,
        scorePercent: scorePercent,
      );
      _resultRecorded = true;
    }
    notifyListeners();
  }
}
