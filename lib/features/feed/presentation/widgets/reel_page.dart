import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';
import '../../../../shared/widgets/ad_widgets.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../application/feed_controller.dart';
import '../reels/concept_reel.dart';
import '../reels/example_reel.dart';
import '../reels/hook_reel.dart';
import '../reels/paywall_reel.dart';
import '../reels/question_reel.dart';
import '../reels/result_reel.dart';

/// One scroll card in the feed (not a full-screen slide anymore).
/// Locked cards (test sets 2/3, bonus examples, adGate) show a
/// rewarded-ad gate until the reward is claimed.
class ReelPage extends StatelessWidget {
  const ReelPage({
    super.key,
    required this.reel,
    required this.controller,
    required this.tamilHints,
    required this.onNext,
    required this.onOpenRoadmap,
    this.onOpenNextDay,
  });

  final Reel reel;
  final FeedController controller;
  final bool tamilHints;
  final VoidCallback onNext;
  final VoidCallback onOpenRoadmap;
  final VoidCallback? onOpenNextDay;

  Future<void> _unlock(BuildContext context) async {
    final ok = await showRewardedAd(
      context,
      rewardLabel: reel.title ?? 'Unlock this card',
    );
    if (!context.mounted || !ok) return;
    await controller.unlockReward(reel.rewardKey ?? reel.id);
  }

  @override
  Widget build(BuildContext context) {
    final locked = controller.isLocked(reel) || reel.type == ReelType.adGate;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: locked ? _gate(context) : _content(),
    );
  }

  Widget _gate(BuildContext context) {
    final isBonus = reel.type == ReelType.bonus || reel.type == ReelType.example;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_rounded, size: 56, color: AppColors.accent),
        const SizedBox(height: 16),
        Text(
          isBonus ? 'Bonus examples 🔒' : 'Test Set ${reel.testSet} 🔒',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          reel.body ??
              'Watch a short ad to unlock this. Same topic, fresh questions — rotate and test again!',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'Watch ad to unlock',
          icon: Icons.smart_display_rounded,
          onPressed: () => _unlock(context),
        ),
        const SizedBox(height: 12),
        const Text('Free examples are already open above ↑',
            style: TextStyle(color: AppColors.textMuted)),
      ],
    );
  }

  Widget _content() {
    switch (reel.type) {
      case ReelType.hook:
        return HookReel(reel: reel);
      case ReelType.concept:
        return ConceptReel(reel: reel, tamilHints: tamilHints);
      case ReelType.example:
      case ReelType.bonus:
        return ExampleReel(reel: reel, tamilHints: tamilHints);
      case ReelType.mcq:
      case ReelType.fillBlank:
      case ReelType.write:
      case ReelType.dragDrop:
      case ReelType.matching:
        return QuestionReel(
          reel: reel,
          controller: controller,
          tamilHints: tamilHints,
          onNext: onNext,
        );
      case ReelType.result:
        return ResultReel(
          controller: controller,
          onOpenRoadmap: onOpenRoadmap,
          onOpenNextDay: onOpenNextDay,
        );
      case ReelType.paywall:
        return PaywallReel(onNext: onNext);
      case ReelType.adGate:
        return const SizedBox.shrink(); // handled by _gate above
    }
  }
}
