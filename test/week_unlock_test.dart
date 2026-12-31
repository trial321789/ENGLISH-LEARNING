import 'package:english_reels/data/services/progress_service.dart';
import 'package:english_reels/data/week_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog: week1 has 5 days, weeks 2-4 present and locked at start', () {
    expect(weekInfoOf(1)!.days.length, 5);
    expect(weekCatalog.map((w) => w.week), [1, 2, 3, 4, 5]);
    final ps = ProgressService();
    expect(ps.isWeekUnlocked(1), isTrue);
    expect(ps.isWeekUnlocked(2), isFalse);
    expect(ps.isWeekUnlocked(3), isFalse);
    expect(ps.isWeekUnlocked(4), isFalse);
    expect(ps.isWeekUnlocked(5), isFalse);
  });

  test('day unlocks sequentially after passing previous day >70', () async {
    final ps = ProgressService();
    expect(ps.isDayUnlocked(1, 1), isTrue);
    expect(ps.isDayUnlocked(1, 2), isFalse);
    await ps.recordDayResult(week: 1, day: 1, scorePercent: 70);
    expect(ps.isDayUnlocked(1, 2), isFalse, reason: '70 is not >70');
    await ps.recordDayResult(week: 1, day: 1, scorePercent: 80);
    expect(ps.isDayUnlocked(1, 2), isTrue);
    expect(ps.isDayUnlocked(1, 3), isFalse);
  });

  test('mistake notebook: wrong recorded, correct clears', () async {
    final ps = ProgressService();
    await ps.recordWrong('w1d1-s1-c0');
    await ps.recordWrong('w1d1-s1-c0');
    expect(ps.wrongCount, 1);
    expect(ps.wrongIds, contains('w1d1-s1-c0'));
    await ps.clearWrong('w1d1-s1-c0');
    expect(ps.wrongCount, 0);
  });

  test('completing week 1 unlocks week 2; ad reward and purchase also unlock', () async {
    final ps = ProgressService();
    for (final d in weekInfoOf(1)!.days) {
      await ps.recordDayResult(week: 1, day: d.day, scorePercent: 90);
    }
    expect(ps.isWeekCompleted(1), isTrue);
    expect(ps.isWeekUnlocked(2), isTrue);
    expect(ps.isWeekUnlocked(3), isFalse);

    await ps.unlockReward('week:3');
    expect(ps.isWeekUnlocked(3), isTrue);

    final ps2 = ProgressService();
    await ps2.setPremium(true);
    expect(ps2.isWeekUnlocked(4), isTrue);
    expect(ps2.isDayUnlocked(4, weekInfoOf(4)!.days[3].day), isTrue);
  });
}
