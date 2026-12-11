import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/week.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/progress_service.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../roadmap/presentation/roadmap_screen.dart';
import '../application/feed_controller.dart';
import 'widgets/action_rail.dart';
import 'widgets/feed_top_bar.dart';
import 'widgets/reel_page.dart';

/// The home screen: a vertical, snap-scrolling feed of lesson reels.
class ReelFeedScreen extends StatefulWidget {
  const ReelFeedScreen({
    super.key,
    required this.contentRepository,
    required this.progressService,
  });

  final ContentRepository contentRepository;
  final ProgressService progressService;

  @override
  State<ReelFeedScreen> createState() => _ReelFeedScreenState();
}

class _ReelFeedScreenState extends State<ReelFeedScreen> {
  final PageController _pageController = PageController();
  FeedController? _controller;
  Week? _week;
  bool _tamilHints = true;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    final week = await widget.contentRepository.loadWeek(1);
    if (!mounted) return;
    setState(() {
      _week = week;
      _controller = FeedController(
        week: week,
        progressService: widget.progressService,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _next() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.currentIndex < controller.reels.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openRoadmap() {
    final week = _week;
    if (week == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadmapScreen(
          week: week,
          progressService: widget.progressService,
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          progressService: widget.progressService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgTop,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: controller.reels.length,
                onPageChanged: controller.onPageChanged,
                itemBuilder: (context, index) {
                  return ReelPage(
                    reel: controller.reels[index],
                    controller: controller,
                    tamilHints: _tamilHints,
                    onNext: _next,
                    onOpenRoadmap: _openRoadmap,
                  );
                },
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: FeedTopBar(
                  controller: controller,
                  onRoadmap: _openRoadmap,
                  onProfile: _openProfile,
                ),
              ),
              Positioned(
                right: 10,
                bottom: 110,
                child: ActionRail(
                  reel: controller.currentReel,
                  tamilHints: _tamilHints,
                  onToggleTamil: () =>
                      setState(() => _tamilHints = !_tamilHints),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
