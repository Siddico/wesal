import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/onboarding/presentation/widgets/onboarding_glass_panel.dart';
import 'package:wassal/features/onboarding/presentation/widgets/onboarding_preview_cards.dart';

/// Flagship single-screen Welcome view (shown once only, 60fps).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 820), vsync: this);
    _heroFade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.62, curve: Curves.easeOut));
    _heroScale = Tween<double>(begin: 0.90, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.70, curve: Curves.easeOutCubic)));
    _sheetFade = CurvedAnimation(parent: _controller, curve: const Interval(0.20, 1.0, curve: Curves.easeOut));
    _sheetSlide = Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.20, 1.0, curve: Curves.easeOutCubic)));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goTo(String route) async {
    await getIt<AuthLocalDataSource>().setOnboardingComplete();
    if (!mounted) return;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.35),
                  radius: 1.25,
                  colors: [Color(0xFF173152), Color(0xFF0A1A30), Color(0xFF050C17)],
                ),
              ),
            ),
          ),
          IslamicPatternBackground(lineColor: palette.gold, opacity: 0.065, cellSize: 58),
          Column(
            children: [
              // Upper Hero Stage
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Column(
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _goTo(AppRoutes.home),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                                ),
                                child: Text(
                                  'تخطي',
                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: FadeTransition(
                                opacity: _heroFade,
                                child: ScaleTransition(
                                  scale: _heroScale,
                                  child: OnboardingPreviewCards(gold: palette.gold),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Anchored Obsidian-Glass Editorial Panel
              FadeTransition(
                opacity: _sheetFade,
                child: SlideTransition(
                  position: _sheetSlide,
                  child: OnboardingGlassPanel(
                    gold: palette.gold,
                    onExplore: () => _goTo(AppRoutes.home),
                    onLogin: () => _goTo(AppRoutes.login),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
