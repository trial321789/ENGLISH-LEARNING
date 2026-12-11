import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../application/feed_controller.dart';

class ResultReel extends StatelessWidget {
  const ResultReel({
    super.key,
    required this.controller,
    required this.onOpenRoadmap,
  });

  final FeedController controller;
  final VoidCallback onOpenRoadmap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answered = controller.answeredCount;
    final correct = controller.correctCount;
    final accuracy =
        answered == 0 ? 0 : ((correct / answered) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Text('DAY COMPLETE', style: theme.textTheme.labelLarge),
        const SizedBox(height: 10),
        Text('Nice work!', style: theme.textTheme.displayMedium),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              _ResultStat(label: 'Accuracy', value: '$accuracy%'),
              _ResultStat(label: 'Correct', value: '$correct/$answered'),
              _ResultStat(label: 'XP', value: '+${controller.sessionXp}'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Keep the streak alive - come back tomorrow for the next reel deck.',
          style: theme.textTheme.bodyMedium,
        ),
        const Spacer(),
        GradientButton(
          label: 'Open roadmap',
          icon: Icons.map_outlined,
          onPressed: onOpenRoadmap,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
