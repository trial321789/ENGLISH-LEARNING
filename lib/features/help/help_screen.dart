import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/gradient_button.dart';
import 'help_data.dart';
import 'tour_screen.dart';

/// ❓ Help — sits ABOVE Settings in the ☰ menu.
/// "Play tour" walks through the whole app step-by-step.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Help ❓'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New here? Play the tour 🎬',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text(
                  'Scroll feed, 5 question types, ☰ menu, dictionary, '
                  'word notifications, ads — ellaame 1 minute-la explain panren!',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: 'Play tour',
                  icon: Icons.play_circle_fill_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const TourScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Quick help',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final step in tourSteps)
            ExpansionTile(
              leading: Icon(step.icon, color: AppColors.accent),
              title: Text(step.title),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.body),
                      const SizedBox(height: 8),
                      Text(step.tamilHint,
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
