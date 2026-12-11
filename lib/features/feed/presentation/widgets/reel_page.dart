import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';
import '../../application/feed_controller.dart';
import '../reels/concept_reel.dart';
import '../reels/example_reel.dart';
import '../reels/hook_reel.dart';
import '../reels/paywall_reel.dart';
import '../reels/question_reel.dart';
import '../reels/result_reel.dart';

/// One full-screen page of the feed. Picks the right reel widget by type.
class ReelPage extends StatelessWidget {
  const ReelPage({
    super.key,
    required this.reel,
    required this.controller,
    required this.tamilHints,
    required this.onNext,
    required this.onOpenRoadmap,
  });

  final Reel reel;
  final FeedController controller;
  final bool tamilHints;
  final VoidCallback onNext;
  final VoidCallback onOpenRoadmap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.feedGradient),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _Glow(color: _accentFor(reel.type), size: 260),
          ),
          const Positioned(
            bottom: 120,
            left: -100,
            child: _Glow(color: AppColors.violet, size: 220),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 76, 64, 20),
              child: _buildContent(context),
            ),
          ),
        ],
      ),
    );
  }

  Color _accentFor(ReelType type) {
    switch (type) {
      case ReelType.hook:
        return AppColors.pink;
      case ReelType.example:
        return AppColors.success;
      case ReelType.mcq:
      case ReelType.fillBlank:
      case ReelType.write:
        return AppColors.accent;
      case ReelType.result:
        return AppColors.success;
      case ReelType.paywall:
        return AppColors.accent;
      case ReelType.concept:
        return AppColors.violet;
    }
  }

  Widget _buildContent(BuildContext context) {
    switch (reel.type) {
      case ReelType.hook:
        return HookReel(reel: reel);
      case ReelType.concept:
        return ConceptReel(reel: reel, tamilHints: tamilHints);
      case ReelType.example:
        return ExampleReel(reel: reel, tamilHints: tamilHints);
      case ReelType.mcq:
      case ReelType.fillBlank:
      case ReelType.write:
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
        );
      case ReelType.paywall:
        return PaywallReel(onNext: onNext);
    }
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
