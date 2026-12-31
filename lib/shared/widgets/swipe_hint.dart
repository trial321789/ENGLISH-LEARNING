import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SwipeHint extends StatelessWidget {
  const SwipeHint({super.key, this.label = 'Scroll down to continue ↓'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.keyboard_arrow_up,
          color: AppColors.textMuted,
          size: 20,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
