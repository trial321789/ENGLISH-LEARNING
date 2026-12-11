import 'package:english_reels/data/models/reel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Reel.fromJson', () {
    test('parses a concept reel', () {
      final reel = Reel.fromJson({
        'id': 'r1',
        'type': 'concept',
        'title': 'HAVE TO',
        'formula': 'S + HAVE TO + V1',
      });

      expect(reel.type, ReelType.concept);
      expect(reel.formula, 'S + HAVE TO + V1');
      expect(reel.question, isNull);
    });

    test('parses an mcq reel', () {
      final reel = Reel.fromJson({
        'id': 'r2',
        'type': 'mcq',
        'xp': 10,
        'question': {
          'prompt': 'I ___ go home.',
          'options': ['have to', 'has to', 'can'],
          'correctIndex': 0,
          'answer': 'have to',
        },
      });

      expect(reel.type, ReelType.mcq);
      expect(reel.question, isNotNull);
      expect(reel.question!.options.length, 3);
      expect(reel.question!.correctIndex, 0);
    });

    test('paywall factory creates a paywall reel', () {
      final reel = Reel.paywall();
      expect(reel.type, ReelType.paywall);
      expect(reel.id, 'app-paywall');
    });
  });
}
