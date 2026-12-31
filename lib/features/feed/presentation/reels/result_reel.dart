import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/services/progress_service.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../application/feed_controller.dart';

class ResultReel extends StatelessWidget {
  const ResultReel({
    super.key,
    required this.controller,
    required this.onOpenRoadmap,
    this.onOpenNextDay,
  });

  final FeedController controller;
  final VoidCallback onOpenRoadmap;
  final VoidCallback? onOpenNextDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passed = controller.passed;
    final score = controller.scorePercent;
    final hasNext = controller.week.days.any((d) => d.day == controller.day.day + 1);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),
        Text(passed ? 'DAY PASSED 🎉' : 'DAY NOT PASSED YET', style: theme.textTheme.labelLarge),
        const SizedBox(height: 10),
        Text(
          passed ? 'சூப்பர் டா! Next day unlocked 🔓' : 'கொஞ்சம் practice பண்ணலாம் 💪',
          style: theme.textTheme.displayMedium,
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              _Stat(label: 'Score', value: '$score%'),
              _Stat(label: 'Correct', value: '${controller.freeCorrect}/${controller.freeSetQuestions.length}'),
              _Stat(label: 'XP', value: '+${controller.sessionXp}'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          passed && !hasNext
              ? 'Week complete! 🎉 Next week unlocked — open the ☰ menu to drill down.'
              : passed
              ? 'Score > ${ProgressService.passThreshold}% — Day ${controller.day.day + 1} is now open in the roadmap.'
              : 'Need > ${ProgressService.passThreshold}% in Set 1 to open the next day. Scroll up: unlock Set 2 / Set 3 with an ad and rotate fresh questions, or replay this day.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        if (passed && hasNext && onOpenNextDay != null)
          GradientButton(
            label: 'Go to Day ${controller.day.day + 1}',
            icon: Icons.arrow_forward_rounded,
            onPressed: onOpenNextDay,
          ),
        if (passed && hasNext) const SizedBox(height: 10),
        GradientButton(
          label: 'Open roadmap',
          icon: Icons.map_outlined,
          onPressed: onOpenRoadmap,
        ),
        const SizedBox(height: 6),
          const Text('Tip: reel.type==result gate uses Set 1 score only.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }
}
