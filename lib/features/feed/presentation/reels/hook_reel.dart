import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';
import '../../../../shared/widgets/swipe_hint.dart';

class HookReel extends StatelessWidget {
  const HookReel({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 36),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'WEEK 1 · REELS',
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(reel.title ?? 'Welcome', style: theme.textTheme.displayLarge),
        const SizedBox(height: 12),
        Text(
          reel.body ?? '',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
          const SizedBox(height: 28),
          const SwipeHint(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
