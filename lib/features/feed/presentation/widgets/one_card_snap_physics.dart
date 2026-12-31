import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// One-scroll-one-card snapping: a fling moves EXACTLY one card and
/// settles perfectly aligned; a slow drag settles to the nearest card.
/// Used by the scroll feed (itemExtent = card height + spacing).
class OneCardSnapPhysics extends ScrollPhysics {
  const OneCardSnapPhysics({required this.itemExtent, super.parent});

  final double itemExtent;

  @override
  OneCardSnapPhysics applyTo(ScrollPhysics? ancestor) {
    return OneCardSnapPhysics(
      itemExtent: itemExtent,
      parent: buildParent(ancestor),
    );
  }

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    // Out of range: let parent (bounce) handle edges.
    if (position.outOfRange) return null;
    if (itemExtent <= 0) return null;

    final page = position.pixels / itemExtent;
    final maxPage = (position.maxScrollExtent / itemExtent).floor();
    int targetPage;
    if (velocity > 120) {
      targetPage = page.floor() + 1;
    } else if (velocity < -120) {
      targetPage = page.ceil() - 1;
    } else {
      targetPage = page.round();
    }
    if (targetPage < 0) targetPage = 0;
    if (targetPage > maxPage) targetPage = maxPage;

    final target = targetPage * itemExtent;
    if ((target - position.pixels).abs() < 0.5 && velocity.abs() < 50) {
      return null;
    }
    return SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 0.6,
        stiffness: 90,
        ratio: 1.05,
      ),
      position.pixels,
      target,
      velocity,
      tolerance: const Tolerance(distance: 0.05, velocity: 0.05),
    );
  }
}
