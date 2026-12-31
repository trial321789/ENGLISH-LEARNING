import 'package:english_reels/data/models/reel.dart';
import 'package:english_reels/data/models/week.dart';
import 'package:english_reels/data/services/progress_service.dart';
import 'package:english_reels/features/feed/application/feed_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('>70% gate: 8/10 passes, 7/10 fails', () {
    final ps = ProgressService();
    final week = Week.fromJson({
      'week': 1,
      'title': 'W1',
      'days': [
        {
          'day': 1,
          'title': 'D1',
          'reels': [for (var i = 0; i < 10; i++) _mcqMap(i)]
        }
      ],
    });
    final c = FeedController(week: week, progressService: ps, dayNumber: 1);
    for (var i = 0; i < 7; i++) {
      c.submitAnswer(c.reels[i], correct: true);
    }
    for (var i = 7; i < 10; i++) {
      c.submitAnswer(c.reels[i], correct: false);
    }
    expect(c.scorePercent, 70);
    expect(c.passed, isFalse);
  });

  test('8/10 passes and Set2 questions do not affect score', () {
    final ps = ProgressService();
    final week = Week.fromJson({
      'week': 1,
      'title': 'W1',
      'days': [
        {
          'day': 1,
          'title': 'D1',
          'reels': [
            for (var i = 0; i < 10; i++) _mcqMap(i),
            ...[for (var i = 0; i < 10; i++) _mcqMap(100 + i, set: 2)]
          ]
        }
      ],
    });
    final c = FeedController(week: week, progressService: ps, dayNumber: 1);
    for (var i = 0; i < 8; i++) {
      c.submitAnswer(c.reels[i], correct: true);
    }
    for (var i = 8; i < 10; i++) {
      c.submitAnswer(c.reels[i], correct: false);
    }
    expect(c.scorePercent, 80);
    expect(c.passed, isTrue);
    final set2 = c.reels.firstWhere((r) => r.testSet == 2);
    c.submitAnswer(set2, correct: false);
    expect(c.scorePercent, 80);
  });

  test('parses dragDrop + matching + locked set', () {
    final drag = Reel.fromJson({
      'id': 'd1',
      'type': 'dragDrop',
      'testSet': 2,
      'locked': true,
      'rewardKey': 'set:w1d1s2',
      'question': {
        'prompt': 'Sort',
        'tokens': ['home', 'I'],
        'answerTokens': ['I', 'home'],
        'answer': 'I home',
      },
    });
    expect(drag.type, ReelType.dragDrop);
    expect(drag.locked, isTrue);
    expect(drag.question!.answerTokens, ['I', 'home']);

    final match = Reel.fromJson({
      'id': 'm1',
      'type': 'matching',
      'question': {
        'prompt': 'Match',
        'pairs': [
          {'left': 'I have to go.', 'right': 'நான் போகணும்.'}
        ],
        'rightShuffled': ['நான் போகணும்.'],
        'answer': 'matched',
      },
    });
    expect(match.type, ReelType.matching);
    expect(match.question!.pairs.single.right, 'நான் போகணும்.');
  });
}

Map<String, dynamic> _mcqMap(int i, {int set = 1}) => {
      'id': 'q$i',
      'type': 'mcq',
      'testSet': set,
      'xp': 10,
      'question': {
        'prompt': 'p$i',
        'options': ['a', 'b'],
        'correctIndex': 0,
        'answer': 'a',
      },
    };
