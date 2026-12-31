import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/question.dart';
import '../../../../data/models/reel.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../data/services/tts_service.dart';
import '../../../../shared/widgets/ad_widgets.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../application/feed_controller.dart';

/// One card for all 5 question types: choosing (MCQ), fill, write,
/// drag & drop, matching. Hints ("clues") are locked behind a
/// rewarded-ad watch — first tap does NOT leak the answer.
class QuestionReel extends StatefulWidget {
  const QuestionReel({
    super.key,
    required this.reel,
    required this.controller,
    required this.tamilHints,
    required this.onNext,
  });

  final Reel reel;
  final FeedController controller;
  final bool tamilHints;
  final VoidCallback onNext;

  @override
  State<QuestionReel> createState() => _QuestionReelState();
}

class _QuestionReelState extends State<QuestionReel> {
  final TextEditingController _textController = TextEditingController();
  int? _selectedIndex;
  bool _submitted = false;
  bool _correct = false;
  bool _listening = false;
  String _heard = '';

  // dragDrop
  final List<String> _placed = [];

  // matching
  int? _selectedLeft;
  final Set<String> _matchedLeft = {};
  final Set<String> _matchedRight = {};
  int _mistakes = 0;
  String? _wrongFlash;

  Question get _question => widget.reel.question!;

  @override
  void initState() {
    super.initState();
    if (widget.controller.isAnswered(widget.reel.id)) {
      _submitted = true;
      _correct = widget.controller.wasCorrect(widget.reel.id);
      if (_correct && _question.kind == QuestionKind.matching) {
        _matchedLeft.addAll(_question.pairs.map((p) => p.left));
        _matchedRight.addAll(_question.pairs.map((p) => p.right));
      }
      if (_correct && _question.kind == QuestionKind.dragDrop) {
        _placed.addAll(_question.answerTokens);
      }
    }
  }

  @override
  void dispose() {
    if (_listening) SpeechService.instance.stop();
    _textController.dispose();
    super.dispose();
  }

  /// 🎤 Speak & check: dictate the answer, auto-checked on final result.
  Future<void> _toggleSpeak() async {
    if (_submitted) return;
    if (_listening) {
      setState(() => _listening = false);
      await SpeechService.instance.stop();
      return;
    }
    final available = await SpeechService.instance.init();
    if (!mounted) return;
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Speech recognition not available on this device')),
      );
      return;
    }
    setState(() {
      _listening = true;
      _heard = '';
    });
    await SpeechService.instance.listen(
      onResult: (words, isFinal) {
        if (!mounted) return;
        setState(() => _heard = words);
        if (isFinal) {
          setState(() => _listening = false);
          if (words.trim().isNotEmpty) {
            _textController.text = words;
            _submitText();
          }
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
  }

  void _finish(bool correct) {
    setState(() {
      _submitted = true;
      _correct = correct;
    });
    widget.controller.submitAnswer(widget.reel, correct: correct);
  }

  void _submitOption(int index) {
    if (_submitted) return;
    setState(() => _selectedIndex = index);
    _finish(index == _question.correctIndex);
  }

  void _submitText() {
    if (_submitted) return;
    final n = _normalize(_textController.text);
    if (n.isEmpty) return;
    _finish(n == _normalize(_question.answer));
  }

  String _normalize(String v) => v
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // ---- drag & drop -------------------------------------------------
  void _submitDragDrop() {
    if (_submitted) return;
    final ok = _placed.length == _question.answerTokens.length &&
        _placed.asMap().entries.every((e) => e.value == _question.answerTokens[e.key]);
    _finish(ok);
  }

  // ---- matching ----------------------------------------------------
  void _tapLeft(int i) {
    if (_submitted) return;
    final left = _question.pairs[i].left;
    if (_matchedLeft.contains(left)) return;
    setState(() => _selectedLeft = i);
  }

  void _tapRight(String right) {
    if (_submitted || _selectedLeft == null) return;
    if (_matchedRight.contains(right)) return;
    final pair = _question.pairs[_selectedLeft!];
    if (pair.right == right) {
      setState(() {
        _matchedLeft.add(pair.left);
        _matchedRight.add(right);
        _selectedLeft = null;
        _wrongFlash = null;
      });
      if (_matchedLeft.length == _question.pairs.length) {
        _finish(_mistakes == 0);
      }
    } else {
      setState(() {
        _mistakes++;
        _wrongFlash = '$right|${_mistakes}';
      });
    }
  }

  Future<void> _watchAdForClue() async {
    final ok = await showRewardedAd(context,
        rewardLabel: 'Clue for this question');
    if (!mounted || !ok) return;
    await widget.controller.unlockReward('hint:${widget.reel.id}');
    if (mounted) setState(() {});
  }

  String get _label => switch (_question.kind) {
        QuestionKind.mcq => 'CHOOSE · தேர்ந்தெடு',
        QuestionKind.fillBlank => 'FILL · நிரப்பு',
        QuestionKind.write => 'WRITE · எழுது',
        QuestionKind.dragDrop => 'DRAG & DROP · இழுத்து வை',
        QuestionKind.matching => 'MATCH · பொருத்து',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _question;
    final hintUnlocked = widget.controller.isHintUnlocked(widget.reel.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Text('Set ${widget.reel.testSet} · +${widget.reel.xp} XP',
            style: theme.textTheme.bodyMedium),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(q.prompt, style: theme.textTheme.headlineMedium),
            ),
            SpeakButton(text: q.prompt.replaceAll('___', 'blank')),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            child: switch (q.kind) {
              QuestionKind.mcq => _buildOptions(theme),
              QuestionKind.dragDrop => _buildDragDrop(theme),
              QuestionKind.matching => _buildMatching(theme),
              _ => _buildTextAnswer(theme),
            },
          ),
        ),
        // Locked clue: watch ad to reveal (do not leak hint for free).
        if (!hintUnlocked && !_submitted)
          TextButton.icon(
            onPressed: _watchAdForClue,
            icon: const Icon(Icons.lock_outline, size: 18),
            label: const Text('Watch ad for clue'),
          ),
        if (hintUnlocked && widget.tamilHints && q.hintTa.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('💡 ${q.hintTa}  ·  ${q.hintEn}',
                style: theme.textTheme.bodyMedium),
          ),
        if (_submitted) ...[
          _FeedbackCard(correct: _correct, explanation: q.explanation),
          const SizedBox(height: 10),
          GradientButton(
              label: 'Continue', icon: Icons.arrow_downward, onPressed: widget.onNext),
        ],
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildOptions(ThemeData theme) {
    return Column(
      children: List.generate(_question.options.length, (index) {
        final option = _question.options[index];
        final isSel = _selectedIndex == index;
        final isCorrect = index == _question.correctIndex;
        var border = AppColors.border;
        var bg = Colors.white.withValues(alpha: 0.05);
        if (_submitted && isCorrect) {
          border = AppColors.success;
          bg = AppColors.success.withValues(alpha: 0.14);
        } else if (_submitted && isSel) {
          border = AppColors.danger;
          bg = AppColors.danger.withValues(alpha: 0.14);
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _submitOption(index),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border)),
              child: Row(children: [
                Expanded(child: Text(option, style: theme.textTheme.bodyLarge)),
                if (_submitted && isCorrect)
                  const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                if (_submitted && isSel && !isCorrect)
                  const Icon(Icons.cancel, color: AppColors.danger, size: 20),
              ]),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTextAnswer(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          enabled: !_submitted,
          style: theme.textTheme.bodyLarge,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitText(),
          decoration: InputDecoration(
            hintText: 'Type your answer…',
            hintStyle: const TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.accent)),
          ),
        ),
        const SizedBox(height: 12),
        if (!_submitted)
          Row(
            children: [
              Expanded(
                child: GradientButton(
                    label: 'Check answer',
                    icon: Icons.check,
                    onPressed: _submitText),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: _listening ? 'Stop listening' : 'Speak your answer',
                iconSize: 26,
                style: IconButton.styleFrom(
                  backgroundColor: _listening
                      ? AppColors.danger
                      : AppColors.violet.withValues(alpha: 0.25),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(52, 52),
                ),
                icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
                onPressed: _toggleSpeak,
              ),
            ],
          ),
        if (_listening || _heard.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_listening ? '🎤 Listening… $_heard' : '🎤 Heard: $_heard',
              style: theme.textTheme.bodyMedium),
        ],
        if (_submitted && !_correct)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Correct answer: ${_question.answer}',
                style: const TextStyle(
                    color: AppColors.success, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }

  Widget _chip(String label, {VoidCallback? onTap, bool placed = false}) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: placed
            ? AppColors.accent.withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
            color: placed ? AppColors.accent : AppColors.border),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
    return placed
        ? GestureDetector(onTap: _submitted ? null : onTap, child: chip)
        : GestureDetector(onTap: _submitted ? null : onTap, child: chip);
  }

  Widget _buildDragDrop(ThemeData theme) {
    final pool = _question.tokens.toList();
    for (final p in _placed) {
      pool.remove(p);
    }
    return DragTarget<String>(
      onAcceptWithDetails: (d) {
        if (!_submitted && !_placed.contains(d.data)) {
          setState(() => _placed.add(d.data));
        }
      },
      builder: (context, candidate, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: candidate.isNotEmpty
                  ? AppColors.accent.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: candidate.isNotEmpty
                      ? AppColors.accent
                      : AppColors.border),
            ),
            child: _placed.isEmpty
                ? const Text('Drop words here in order… drag or tap ↓',
                    style: TextStyle(color: AppColors.textMuted))
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final w in _placed)
                        _chip(w,
                            placed: true,
                            onTap: () => setState(() => _placed.remove(w))),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in pool)
                Draggable<String>(
                  data: w,
                  feedback: Material(
                    color: Colors.transparent,
                    child: _chip(w, placed: true),
                  ),
                  childWhenDragging: Opacity(opacity: 0.3, child: _chip(w)),
                  child: _chip(w,
                      onTap: () => setState(() => _placed.add(w))),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!_submitted)
            GradientButton(
              label: 'Check sentence',
              icon: Icons.check,
              onPressed: _placed.length == _question.answerTokens.length
                  ? _submitDragDrop
                  : null,
            ),
          if (_submitted && !_correct)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Correct: ${_question.answerTokens.join(' ')}',
                  style: const TextStyle(
                      color: AppColors.success, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  Widget _buildMatching(ThemeData theme) {
    final q = _question;
    final rights = q.rightShuffled.isNotEmpty
        ? q.rightShuffled
        : q.pairs.map((p) => p.right).toList();
    Widget cell(String label, bool active, bool done, bool wrong,
        VoidCallback? onTap) {
      final color = done
          ? AppColors.success
          : wrong
              ? AppColors.danger
              : active
                  ? AppColors.accent
                  : AppColors.border;
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: done || active ? 0.18 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Text(label,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < q.pairs.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: cell(
                    q.pairs[i].left,
                    _selectedLeft == i,
                    _matchedLeft.contains(q.pairs[i].left),
                    false,
                    _submitted ? null : () => _tapLeft(i),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: cell(
                    rights[i],
                    false,
                    _matchedRight.contains(rights[i]),
                    _wrongFlash?.startsWith(rights[i]) ?? false,
                    _submitted ? null : () => _tapRight(rights[i]),
                  ),
                ),
              ],
            ),
          ),
        Text(
          _submitted
              ? (_correct ? 'All matched ✓' : 'Some pairs were wrong')
              : 'Tap left, then its match · Mistakes: $_mistakes',
          style: theme.textTheme.bodyMedium,
        ),
        if (_submitted && !_correct)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(q.pairs.map((p) => '${p.left} → ${p.right}').join('\n'),
                style: const TextStyle(color: AppColors.success)),
          ),
      ],
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.correct, required this.explanation});
  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.danger;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(correct ? Icons.check_circle : Icons.info, color: color, size: 18),
            const SizedBox(width: 8),
            Text(correct ? 'Correct! சூப்பர் டா 🎉' : 'Not quite — பார்த்து வா',
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ]),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(explanation, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
