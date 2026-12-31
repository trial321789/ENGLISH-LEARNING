import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';
import '../../../../shared/widgets/swipe_hint.dart';

class ConceptReel extends StatelessWidget {
  const ConceptReel({
    super.key,
    required this.reel,
    required this.tamilHints,
  });

  final Reel reel;
  final bool tamilHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Scrollable Column: fixed Spacer overflowed on short screens.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
        const SizedBox(height: 12),
        Text('CONCEPT', style: theme.textTheme.labelLarge),
        const SizedBox(height: 10),
        Text(reel.title ?? '', style: theme.textTheme.displayMedium),
        if (reel.formula != null) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              reel.formula!,
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
        if (reel.body != null) ...[
          const SizedBox(height: 20),
          Text(reel.body!, style: theme.textTheme.bodyLarge),
        ],
        if (tamilHints && reel.tamilHint != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.violet.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.violet.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.translate,
                  size: 18,
                  color: AppColors.violet,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reel.tamilHint!,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
          const SizedBox(height: 18),
          const SwipeHint(),
        ],
      ),
    );
  }
}
