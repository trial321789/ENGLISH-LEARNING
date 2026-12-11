import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/question.dart';
import '../../../../data/models/reel.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../application/feed_controller.dart';

/// One reel for all interactive question types: MCQ, fill blank and write.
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

  @override
  void initState() {
    super.initState();
    if (widget.controller.isAnswered(widget.reel.id)) {
      _submitted = true;
      _correct = widget.controller.wasCorrect(widget.reel.id);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Question get _question => widget.reel.question!;

  void _submitOption(int index) {
    if (_submitted) return;
    setState(() {
      _selectedIndex = index;
      _submitted = true;
      _correct = index == _question.correctIndex;
    });
    widget.controller.submitAnswer(widget.reel, correct: _correct);
  }

  void _submitText() {
    if (_submitted) return;
    final normalized = _normalize(_textController.text);
    if (normalized.isEmpty) return;
    final correct = normalized == _normalize(_question.answer);
    setState(() {
      _submitted = true;
      _correct = correct;
    });
    widget.controller.submitAnswer(widget.reel, correct: correct);
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kind = _question.kind;
    final label = kind == QuestionKind.mcq
        ? 'CHOOSE THE RIGHT ANSWER'
        : kind == QuestionKind.fillBlank
            ? 'FILL IN THE BLANK'
            : 'WRITE THE SENTENCE';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 14),
        Text(_question.prompt, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 22),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: kind == QuestionKind.mcq
                ? _buildOptions(theme)
                : _buildTextAnswer(theme),
          ),
        ),
        if (_submitted) ...[
          _FeedbackCard(
            correct: _correct,
            explanation: _question.explanation,
          ),
          const SizedBox(height: 12),
          GradientButton(
            label: 'Continue',
            icon: Icons.keyboard_arrow_up,
            onPressed: widget.onNext,
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildOptions(ThemeData theme) {
    return Column(
      children: List.generate(_question.options.length, (index) {
        final option = _question.options[index];
        final isSelected = _selectedIndex == index;
        final isCorrectOption = index == _question.correctIndex;

        var borderColor = AppColors.border;
        var background = Colors.white.withValues(alpha: 0.05);
        if (_submitted) {
          if (isCorrectOption) {
            borderColor = AppColors.success;
            background = AppColors.success.withValues(alpha: 0.14);
          } else if (isSelected) {
            borderColor = AppColors.danger;
            background = AppColors.danger.withValues(alpha: 0.14);
          }
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _submitOption(index),
            child: Ink(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(option, style: theme.textTheme.bodyLarge),
                  ),
                  if (_submitted && isCorrectOption)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 20,
                    ),
                  if (_submitted && isSelected && !isCorrectOption)
                    const Icon(
                      Icons.cancel,
                      color: AppColors.danger,
                      size: 20,
                    ),
                ],
              ),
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
            hintText: 'Type your answer...',
            hintStyle: const TextStyle(color: AppColors.textMuted),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.accent),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (!_submitted)
          GradientButton(
            label: 'Check answer',
            icon: Icons.check,
            onPressed: _submitText,
          ),
        if (_submitted && !_correct)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Correct answer: ${_question.answer}',
              style: const TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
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
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle : Icons.info,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : 'Not quite',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(explanation, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
