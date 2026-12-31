import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Animated fun backdrop for the scroll feed: drifting gradient blobs
/// + floating shapes/emoji, so scrolling feels alive (anti doom-scroll
/// boredom) without covering the cards.
class FunBackground extends StatefulWidget {
  const FunBackground({super.key});

  @override
  State<FunBackground> createState() => _FunBackgroundState();
}

class _FunBackgroundState extends State<FunBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  static const _items = <(String, double, double, double)>[
    ('✨', 0.08, 0.12, 26),
    ('💬', 0.85, 0.20, 30),
    ('⭐', 0.70, 0.55, 22),
    ('🎯', 0.15, 0.65, 28),
    ('🔥', 0.90, 0.80, 24),
    ('💡', 0.45, 0.35, 20),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final drift = sin(t * pi * 2) * 18;
        return Stack(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.feedGradient),
              child: SizedBox.expand(),
            ),
            Positioned(
              top: -90 + drift,
              right: -70,
              child: _blob(AppColors.pink, 280),
            ),
            Positioned(
              bottom: 60 - drift,
              left: -110,
              child: _blob(AppColors.violet, 260),
            ),
            Positioned(
              top: size.height * 0.45,
              right: 30 + drift * 0.6,
              child: _blob(AppColors.accent, 150),
            ),
            for (var i = 0; i < _items.length; i++)
              Positioned(
                left: size.width * _items[i].$2,
                top: size.height * _items[i].$3 +
                    sin(t * pi * 2 + i) * (10 + i * 2),
                child: Opacity(
                  opacity: 0.5,
                  child: Text(
                    _items[i].$1,
                    style: TextStyle(fontSize: _items[i].$4),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _blob(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.20),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      );
}
