import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/dictionary_words.dart';
import '../../shared/widgets/gradient_button.dart';

/// 📖 Word dictionary + 🎲 Guess-the-word game.
/// Guess: Tamil meaning/brief shown — tap the correct English word.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  int _guessIndex = 0;
  String? _picked;

  List<String> _optionsFor(DictWord w) {
    final rnd = Random(w.word.length * 31 + _guessIndex * 7);
    final others = dictionaryWords.where((d) => d.word != w.word).toList()
      ..shuffle(rnd);
    final opts = [w.word, ...others.take(3).map((d) => d.word)];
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

  void _openDetail(DictWord w) {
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
            Text(w.word,
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('🇹🇦 ${w.tamil}',
                style: const TextStyle(
                    fontSize: 18, color: AppColors.accent)),
            const SizedBox(height: 16),
            if (w.synonyms.isNotEmpty) ...[
              const Text('Synonyms (ஒத்த சொற்கள்)',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in w.synonyms)
                  Chip(
                      label: Text(s),
                      backgroundColor:
                          AppColors.success.withValues(alpha: 0.15)),
              ]),
              const SizedBox(height: 14),
            ],
            if (w.antonyms.isNotEmpty) ...[
              const Text('Antonyms (எதிர்ச்சொற்கள்)',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in w.antonyms)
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
            Text(w.brief),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text('“${w.example}”'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guess = _guessWord;
    final options = _optionsFor(guess);
    final filtered = _filtered;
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
                Text('“${guess.brief}”',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18)),
                const SizedBox(height: 4),
                Text('Tamil clue: ${guess.tamil}',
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
                    _picked == guess.word
                        ? 'Correct da! 🎉 “${guess.word}”'
                        : 'Illa! Correct answer: “${guess.word}” (${guess.tamil})',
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
          if (filtered.isEmpty)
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
