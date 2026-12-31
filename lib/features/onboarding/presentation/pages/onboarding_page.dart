import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/onboarding/presentation/widgets/onboarding_glass_panel.dart';
import 'package:wassal/features/onboarding/presentation/widgets/onboarding_preview_cards.dart';

/// Single-screen glassmorphic Welcome view (shown once only).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cardsFade;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 780), vsync: this);
    _cardsFade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic));
    _sheetFade = CurvedAnimation(parent: _controller, curve: const Interval(0.22, 1.0, curve: Curves.easeOut));
    _sheetSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic)));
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
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A3452), Color(0xFF0E1D30), Color(0xFF07101C)],
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            left: -60,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [palette.gold.withValues(alpha: 0.26), Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          IslamicPatternBackground(lineColor: palette.gold, opacity: 0.08, cellSize: 64),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    children: [
                      Row(children: [
                        const Hero(tag: 'app_logo', child: AppLogoMark(size: 52, darkSurface: true)),
                        const Spacer(),
                        TextButton(
                          onPressed: () => _goTo(AppRoutes.home),
                          style: TextButton.styleFrom(foregroundColor: Colors.white70),
                          child: const Text('تخطي'),
                        ),
                      ]),
                      const SizedBox(height: 28),
                      FadeTransition(opacity: _cardsFade, child: OnboardingPreviewCards(gold: palette.gold)),
                      const SizedBox(height: 32),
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
