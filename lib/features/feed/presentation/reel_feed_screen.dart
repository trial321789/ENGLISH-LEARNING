import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/week.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/progress_service.dart';
import '../../../data/services/word_notification_service.dart';
import '../../../data/services/word_pack_service.dart';
import '../../../data/week_catalog.dart';
import '../../dictionary/dictionary_screen.dart';
import '../../dictionary/whats_new_dialog.dart';
import '../../help/tour_screen.dart';
import '../../../shared/widgets/ad_widgets.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../roadmap/presentation/roadmap_screen.dart';
import '../application/feed_controller.dart';
import 'widgets/action_rail.dart';
import 'widgets/feed_top_bar.dart';
import 'widgets/fun_background.dart';
import 'widgets/ham_menu.dart';
import 'widgets/one_card_snap_physics.dart';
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
    this.weekNumber = 1,
    this.testOut = false,
  });

  final ContentRepository contentRepository;
  final ProgressService progressService;
  final int dayNumber;
  final int weekNumber;

  /// Placement test-out: Set 1 only, to skip ahead.
  final bool testOut;

  @override
  State<ReelFeedScreen> createState() => _ReelFeedScreenState();
}

class _ReelFeedScreenState extends State<ReelFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  FeedController? _controller;
  Week? _week;
  bool _tamilHints = true;
  int _day = 1;
  int _weekNo = 1;
  bool _testOut = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _day = widget.dayNumber;
    _weekNo = widget.weekNumber;
    _testOut = widget.testOut;
    _loadContent();
    WordNotificationService.instance.pendingWord.addListener(_onPendingWord);
    // Word-pack update: show What's New once per bundled version,
    // right when the app opens.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pack = WordPackService.instance;
      if (!pack.isLoaded) await pack.load();
      // Quarterly word-pack bunch? Check the repo in the background.
      await pack.checkForRemoteUpdate();
      if (!mounted || !pack.shouldShowWhatsNew) return;
      final updated = await showWhatsNewDialog(context);
      if (!mounted) return;
      if (updated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Word pack updated to v${pack.appliedVersion} ✅ (${pack.entryCount} words)'),
          ),
        );
      }
      // Cold-launched by a notification tap?
      _onPendingWord();
      if (!mounted) return;
      // First launch ever: auto-play the tour once.
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || (prefs.getBool('tour_seen_v1') ?? false)) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TourScreen()),
      );
      await prefs.setBool('tour_seen_v1', true);
    });
  }

  void _onPendingWord() {
    final word = WordNotificationService.instance.pendingWord.value;
    if (word == null || word.isEmpty || !mounted) return;
    WordNotificationService.instance.pendingWord.value = null;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DictionaryScreen(initialWord: word),
      ),
    );
  }

  @override
  void dispose() {
    WordNotificationService.instance.pendingWord
        .removeListener(_onPendingWord);
    _scrollController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadContent() async {
    await _loadWeekDay(_weekNo, _day);
  }

  Future<void> _loadWeekDay(int weekNo, int day) async {
    final week = await widget.contentRepository.loadWeek(weekNo);
    if (!mounted) return;
    final old = _controller;
    setState(() {
      _week = week;
      _weekNo = weekNo;
      _day = day;
      _controller = FeedController(
        week: week,
        progressService: widget.progressService,
        dayNumber: day,
        testOut: _testOut,
      );
    });
    old?.dispose();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _openDayFromMenu(int weekNo, int day, {bool testOut = false}) {
    Navigator.of(context).pop(); // close drawer
    _testOut = testOut;
    _loadWeekDay(weekNo, day);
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
    final days = c.week.days.map((d) => d.day).toList()..sort();
    final idx = days.indexOf(c.day.day);
    if (idx >= 0 && idx < days.length - 1) {
      _loadWeekDay(c.week.week, days[idx + 1]);
      return;
    }
    // Last day of this week → first day of next week (if unlocked by
    // completion / ad / purchase, enforced again in the ham menu).
    final nextWeek = c.week.week + 1;
    final nextInfo = weekInfoOf(nextWeek);
    if (nextInfo != null &&
        nextInfo.days.isNotEmpty &&
        widget.progressService.isWeekUnlocked(nextWeek)) {
      _loadWeekDay(nextWeek, nextInfo.days.first.day);
      return;
    }
    _openRoadmap();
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
      key: _scaffoldKey,
      backgroundColor: AppColors.bgTop,
      drawer: HamMenu(
        progressService: widget.progressService,
        currentWeek: _weekNo,
        currentDay: _day,
        onOpenDay: _openDayFromMenu,
      ),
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
                physics: OneCardSnapPhysics(
                    itemExtent: cardHeight + 16,
                    parent: const BouncingScrollPhysics()),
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
                  onMenu: () => _scaffoldKey.currentState?.openDrawer(),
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
