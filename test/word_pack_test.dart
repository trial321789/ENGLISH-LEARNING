import 'package:english_reels/data/services/word_pack_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('word pack: 4380 entries = 12/day x 365, each with syn+ant', () async {
    final svc = WordPackService.instance;
    await svc.load();
    expect(svc.isLoaded, isTrue);
    expect(svc.entryCount, 4380);
    expect(svc.pack!.entriesPerDay, 12);
    expect(svc.pack!.generatedForDays, 365);
    for (final e in svc.pack!.entries) {
      expect(e.word.trim(), isNotEmpty);
      expect(e.tamil.trim(), isNotEmpty);
      expect(e.synonym.trim(), isNotEmpty);
      expect(e.antonym.trim(), isNotEmpty);
      expect(e.synonym, isNot(e.word));
      expect(e.antonym, isNot(e.word));
    }
  });

  test('wordsForDay: 12 deterministic words, differs by day', () async {
    final svc = WordPackService.instance;
    await svc.load();
    final a = svc.wordsForDay(DateTime(2026, 3, 10));
    final b = svc.wordsForDay(DateTime(2026, 3, 10));
    final c = svc.wordsForDay(DateTime(2026, 3, 11));
    expect(a.length, 12);
    expect(a.map((e) => e.word), b.map((e) => e.word));
    expect(a.map((e) => e.word), isNot(c.map((e) => e.word)));
    expect(a.map((e) => e.word).toSet().length, 12);
    // Lemma dedupe: no run/runs-style repeats within a day.
    final lemmas = a.map((e) => WordPackService.lemmaOf(e.word)).toSet();
    expect(lemmas.length, 12);
  });

  test('version compare + pending quarterly update flow', () async {
    final svc = WordPackService.instance;
    await svc.load();
    expect(svc.bundledVersion, '1.2.0');
    expect(svc.hasPendingUpdate, isTrue,
        reason: 'fresh install has applied=0.0.0, bundled=1.2.0');
    expect(
        svc.pendingUpdates.map((u) => u.version), ['1.0.0', '1.1.0', '1.2.0']);
    expect(svc.shouldShowWhatsNew, isTrue);
    await svc.applyUpdate();
    expect(svc.hasPendingUpdate, isFalse);
    expect(svc.shouldShowWhatsNew, isFalse);
  });
}
