import 'package:flutter/foundation.dart';

import '../../../data/models/reel.dart';
import '../../../data/models/week.dart';
import '../../../data/services/progress_service.dart';

/// Drives the reel feed: ordering, answers, XP for the current session.
class FeedController extends ChangeNotifier {
  FeedController({
    required this.week,
    required this.progressService,
    this.premium = false,
  }) {
    final day = week.days.isNotEmpty ? week.days.first : null;
    if (day != null) {
      _reels.addAll(day.reels);
    }
    if (!premium) {
      // Insert the paywall reel right before the result reel.
      final insertAt = _reels.length > 1 ? _reels.length - 1 : _reels.length;
      _reels.insert(insertAt, Reel.paywall());
    }
  }

  final Week week;
  final ProgressService progressService;
  final bool premium;

  final List<Reel> _reels = <Reel>[];
  final Map<String, bool> _answers = <String, bool>{};
  int _index = 0;
  int _sessionXp = 0;

  List<Reel> get reels => List.unmodifiable(_reels);
  int get currentIndex => _index;
  Reel get currentReel => _reels[_index];
  int get sessionXp => _sessionXp;
  int get answeredCount => _answers.length;
  int get correctCount =>
      _answers.values.where((correct) => correct).length;
  double get progress =>
      _reels.isEmpty ? 0 : (_index + 1) / _reels.length;

  bool isAnswered(String reelId) => _answers.containsKey(reelId);
  bool wasCorrect(String reelId) => _answers[reelId] ?? false;

  void onPageChanged(int index) {
    _index = index;
    final reel = _reels[index];
    if (reel.type == ReelType.result && week.days.isNotEmpty) {
      progressService.completeDay(
        week: week.week,
        day: week.days.first.day,
      );
    }
    notifyListeners();
  }

  void submitAnswer(Reel reel, {required bool correct}) {
    if (isAnswered(reel.id)) return;
    _answers[reel.id] = correct;
    if (correct) {
      _sessionXp += reel.xp;
      progressService.addXp(reel.xp);
    }
    notifyListeners();
  }
}
