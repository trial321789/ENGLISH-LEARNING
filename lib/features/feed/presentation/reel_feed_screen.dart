import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/week.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/progress_service.dart';
import '../../../shared/widgets/ad_widgets.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../roadmap/presentation/roadmap_screen.dart';
import '../application/feed_controller.dart';
import 'widgets/action_rail.dart';
import 'widgets/feed_top_bar.dart';
import 'widgets/fun_background.dart';
import 'widgets/reel_page.dart';

/// Home: a continuous vertical SCROLL feed (replaces doom-scroll).
/// One card flows into the next — no slides, no snap paging.
/// Bottom-fixed banner ad placeholder; rewarded ads unlock locked cards.
class ReelFeedScreen extends StatefulWidget {
  const ReelFeedScreen({
    super.key,
    required this.contentRepository,
    required this.progressService,
    this.dayNumber = 1,
  });

  final ContentRepository contentRepository;
  final ProgressService progressService;
  final int dayNumber;

  @override
  State<ReelFeedScreen> createState() => _ReelFeedScreenState();
}

class _ReelFeedScreenState extends State<ReelFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  FeedController? _controller;
  Week? _week;
  bool _tamilHints = true;
  int _day = 1;

  @override
  void initState() {
    super.initState();
    _day = widget.dayNumber;
    _loadContent();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadContent() async {
    final week = await widget.contentRepository.loadWeek(1);
    if (!mounted) return;
    setState(() {
      _week = week;
      _controller = FeedController(
        week: week,
        progressService: widget.progressService,
        dayNumber: _day,
      );
    });
  }

  double get _cardExtent => MediaQuery.sizeOf(context).height * 0.78 + 16;

  void _scrollToIndex(int index) {
    if (!_scrollController.hasClients) return;
    final target = (index * _cardExtent).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    final c = _controller;
    if (c == null) return;
    if (c.currentIndex < c.reels.length - 1) {
      _scrollToIndex(c.currentIndex + 1);
    }
  }

  void _openNextDay() {
    final c = _controller;
    if (c == null) return;
    final next = c.day.day + 1;
    if (!c.week.days.any((d) => d.day == next)) return;
    _day = next;
    _controller?.dispose();
    _controller = FeedController(
      week: c.week,
      progressService: widget.progressService,
      dayNumber: next,
    );
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    setState(() {});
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
            progressService: widget.progressService),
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

    final cardHeight = MediaQuery.sizeOf(context).height * 0.78;
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Stack(
            children: [
              const Positioned.fill(child: FunBackground()),
              NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n is ScrollUpdateNotification) {
                    final idx = (n.metrics.pixels / _cardExtent).round();
                    if (idx != controller.currentIndex) {
                      controller.onPageChanged(idx);
                    }
                  }
                  return false;
                },
                child: ListView.builder(
                controller: _scrollController,
                itemExtent: cardHeight + 16,
                padding: const EdgeInsets.fromLTRB(0, 92, 0, 96),
                itemCount: controller.reels.length,
                itemBuilder: (context, index) {
                  return SizedBox(
                    height: cardHeight,
                    child: ReelPage(
                      reel: controller.reels[index],
                      controller: controller,
                      tamilHints: _tamilHints,
                      onNext: _next,
                      onOpenRoadmap: _openRoadmap,
                      onOpenNextDay: _openNextDay,
                    ),
                  );
                },
                ),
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
                bottom: 96,
                child: ActionRail(
                  reel: controller.currentReel,
                  tamilHints: _tamilHints,
                  onToggleTamil: () =>
                      setState(() => _tamilHints = !_tamilHints),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: BannerAdPlaceholder(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
