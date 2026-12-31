import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';
import '../../../../data/services/tts_service.dart';
import '../../../../shared/widgets/swipe_hint.dart';

class ExampleReel extends StatelessWidget {
  const ExampleReel({
    super.key,
    required this.reel,
    required this.tamilHints,
  });

  final Reel reel;
  final bool tamilHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text('EXAMPLES', style: theme.textTheme.labelLarge),
        const SizedBox(height: 10),
        Text(reel.title ?? 'Examples', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 18),
        // Plain Column (not ListView): cards live inside the outer
        // scroll feed, nested scrolling would fight the finger.
        for (var i = 0; i < reel.examples.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Builder(builder: (context) {
            final example = reel.examples[i];
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(example.en, style: theme.textTheme.bodyLarge),
                        if (tamilHints && example.ta.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(example.ta, style: theme.textTheme.bodyMedium),
                        ],
                      ],
                    ),
                  ),
                  SpeakButton(text: example.en),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: 12),
        const SwipeHint(),
      ],
    );
  }
}
