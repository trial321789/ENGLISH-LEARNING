import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/dictionary_words.dart';
import '../../data/models/word_pack.dart';
import '../../data/services/tts_service.dart';
import '../../data/services/word_pack_service.dart';
import '../../shared/widgets/gradient_button.dart';

/// 📖 Word dictionary + 🎲 Guess-the-word game.
/// Guess: Tamil meaning/brief shown — tap the correct English word.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key, this.initialWord});

  /// When opened from a notification tap, pre-search this word and
  /// auto-open its detail sheet.
  final String? initialWord;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  bool _autoOpened = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialWord;
    if (initial != null && initial.isNotEmpty) {
      _search.text = initial;
      _query = initial;
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoOpen(initial));
    }
  }

  void _autoOpen(String word) {
    if (_autoOpened || !mounted) return;
    _autoOpened = true;
    final svc = WordPackService.instance;
    if (svc.isLoaded) {
      final entry = svc.findByWord(word);
      if (entry != null) {
        _openEntryDetail(entry);
        return;
      }
    }
    for (final w in dictionaryWords) {
      if (w.word.toLowerCase() == word.trim().toLowerCase()) {
        _openDetail(w);
        return;
      }
    }
  }
  int _guessIndex = 0;
  String? _picked;

  // Guess source: full 4,380-entry word pack when loaded (random by
  // usage seed), else the curated 70-word dictionary.
  WordPackEntry? get _packGuess {
    final svc = WordPackService.instance;
    if (!svc.isLoaded || svc.entryCount == 0) return null;
    final seed = _dailyWordIndex * 97 + _guessIndex * 7919;
    return svc.pack!.entries[seed % svc.entryCount];
  }

  List<String> _optionsForWord(String answer) {
    final rnd = Random(answer.length * 31 + _guessIndex * 7);
    final svc = WordPackService.instance;
    final pool = svc.isLoaded
        ? svc.pack!.entries.map((e) => e.word).toList()
        : dictionaryWords.map((w) => w.word).toList();
    final others = pool.where((w) => w != answer).toList()..shuffle(rnd);
    final opts = [answer, ...others.take(3)];
    opts.shuffle(rnd);
    return opts;
  }

  DictWord get _guessWord =>
      dictionaryWords[(_dailyWordIndex + _guessIndex) % dictionaryWords.length];

  int get _dailyWordIndex {
    final now = DateTime.now();
    return now.difference(DateTime(now.year, 1, 1)).inDays %
        dictionaryWords.length;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<DictWord> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return dictionaryWords;
    return dictionaryWords
        .where((w) =>
            w.word.toLowerCase().contains(q) ||
            w.tamil.contains(q) ||
            w.synonyms.any((s) => s.toLowerCase().contains(q)) ||
            w.antonyms.any((s) => s.toLowerCase().contains(q)))
        .toList();
  }

  void _openDetail(DictWord w) => _showSheet(
        title: w.word,
        tamil: w.tamil,
        synonyms: w.synonyms,
        antonyms: w.antonyms,
        brief: w.brief,
        example: w.example,
      );

  void _openEntryDetail(WordPackEntry e) => _showSheet(
        title: e.word,
        tamil: e.tamil,
        synonyms: [e.synonym],
        antonyms: [e.antonym],
        brief: e.brief,
        example: e.example,
      );

  void _showSheet({
    required String title,
    required String tamil,
    required List<String> synonyms,
    required List<String> antonyms,
    required String brief,
    required String example,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w800)),
                ),
                SpeakButton(text: title, size: 28),
              ],
            ),
            const SizedBox(height: 6),
            Text('🇹🇦 ${tamil}',
                style: const TextStyle(
                    fontSize: 18, color: AppColors.accent)),
            const SizedBox(height: 16),
            if (synonyms.isNotEmpty) ...[
              const Text('Synonyms (ஒத்த சொற்கள்)',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in synonyms)
                  Chip(
                      label: Text(s),
                      backgroundColor:
                          AppColors.success.withValues(alpha: 0.15)),
              ]),
              const SizedBox(height: 14),
            ],
            if (antonyms.isNotEmpty) ...[
              const Text('Antonyms (எதிர்ச்சொற்கள்)',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in antonyms)
                  Chip(
                      label: Text(s),
                      backgroundColor:
                          AppColors.danger.withValues(alpha: 0.15)),
              ]),
              const SizedBox(height: 14),
            ],
            const Text('Brief (சுருக்கம்)',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(brief),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(child: Text('“${example}”')),
                  SpeakButton(text: example),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final packGuess = _packGuess;
    final fallback = _guessWord;
    final guessWord = packGuess?.word ?? fallback.word;
    final guessBrief = packGuess?.brief ?? fallback.brief;
    final guessTamil = packGuess?.tamil ?? fallback.tamil;
    final options = _optionsForWord(guessWord);
    final filtered = _filtered;
    final packSvc = WordPackService.instance;
    final todaysWords =
        packSvc.isLoaded ? packSvc.wordsForDay(DateTime.now()) : const [];
    final packResults =
        (_query.trim().isNotEmpty && packSvc.isLoaded)
            ? packSvc.search(_query)
            : const <WordPackEntry>[];
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Dictionary 📖'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---- Guess the word ----
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🎲 GUESS THE WORD',
                    style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
                const SizedBox(height: 8),
                Text('“$guessBrief”',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18)),
                const SizedBox(height: 4),
                Text('Tamil clue: $guessTamil',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in options)
                      ChoiceChip(
                        label: Text(o),
                        selected: _picked == o,
                        onSelected: _picked == null
                            ? (_) => setState(() => _picked = o)
                            : null,
                      ),
                  ],
                ),
                if (_picked != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _picked == guessWord
                        ? 'Correct da! 🎉 “$guessWord”'
                        : 'Illa! Correct answer: “$guessWord” ($guessTamil)',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  GradientButton(
                    label: 'Next guess',
                    icon: Icons.casino_rounded,
                    onPressed: () => setState(() {
                      _guessIndex++;
                      _picked = null;
                    }),
                  ),
                ],
              ],
            ),
          ),
          if (todaysWords.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Today\'s 12 words 📅',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('From the 4,380 word pack — same 12 in today\'s notifications.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 8),
            for (final e in todaysWords)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.today_rounded,
                    color: AppColors.accent, size: 20),
                title: Text(e.word,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${e.tamil} · Syn: ${e.synonym} · Ant: ${e.antonym}',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openEntryDetail(e),
              ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search word, Tamil, synonym…',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${filtered.length} words · tap a word for synonyms, antonyms & brief',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 10),
          for (final w in filtered)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(w.word,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${w.tamil} · ${w.brief}',
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetail(w),
            ),
          if (packResults.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('From word pack (4,380) 📦',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final e in packResults)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inventory_2_outlined,
                    color: AppColors.violet, size: 20),
                title: Text(e.word,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${e.tamil} · Syn: ${e.synonym} · Ant: ${e.antonym}',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openEntryDetail(e),
              ),
          ],
          if (filtered.isEmpty && packResults.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text('No words found — try another search 🔍',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }
}
