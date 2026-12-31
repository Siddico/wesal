import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/splash/splash_emblem.dart';

/// Flagship serene splash screen using a SINGLE AnimationController (60fps).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale, _logoFade, _outerRingScale, _outerRingFade;
  late final Animation<double> _innerRingScale, _glowOpacity, _textFade, _progress;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1650), vsync: this);
    _logoScale = Tween<double>(begin: 0.72, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.52, curve: Curves.easeOutBack)));
    _logoFade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.36, curve: Curves.easeOut));
    _innerRingScale = Tween<double>(begin: 0.82, end: 1.08)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.10, 0.78, curve: Curves.easeOutCubic)));
    _outerRingScale = Tween<double>(begin: 0.86, end: 1.32)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.16, 0.92, curve: Curves.easeOutCubic)));
    _outerRingFade = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.42), weight: 32),
      TweenSequenceItem(tween: Tween(begin: 0.42, end: 0.06), weight: 68),
    ]).animate(_controller);
    _glowOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.34), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 0.34, end: 0.22), weight: 55),
    ]).animate(_controller);
    _textFade = CurvedAnimation(parent: _controller, curve: const Interval(0.30, 0.74, curve: Curves.easeOutCubic));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.30), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.30, 0.74, curve: Curves.easeOutCubic)));
    _progress = CurvedAnimation(parent: _controller, curve: const Interval(0.12, 1.0, curve: Curves.easeInOutCubic));
    _controller.forward();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(milliseconds: 1850));
    if (!mounted) return;
    final local = getIt<AuthLocalDataSource>();
    if (FirebaseAuth.instance.currentUser != null) {
      context.read<AuthBloc>().add(const GetCurrentUserEvent());
      context.go(AppRoutes.home);
      return;
    }
    await local.clearCache();
    final done = await local.isOnboardingComplete();
    if (!mounted) return;
    context.go(done ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFC6A45B);
    const goldLight = Color(0xFFE5CE94);
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.18), radius: 1.15,
                colors: [Color(0xFF1B3554), Color(0xFF0E1D30), Color(0xFF060E18)],
              ),
            ),
          ),
        ),
          IslamicPatternBackground(lineColor: context.palette.gold, opacity: 0.075, cellSize: 60),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                SplashEmblem(
                  glowOpacity: _glowOpacity, outerRingFade: _outerRingFade,
                  outerRingScale: _outerRingScale, innerRingScale: _innerRingScale,
                  logoFade: _logoFade, logoScale: _logoScale, gold: gold, goldLight: goldLight,
                ),
                const SizedBox(height: 14),
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(children: [
                      Container(
                        width: 46, height: 1.5, margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.transparent, goldLight.withValues(alpha: 0.8), Colors.transparent]),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Text(
                          'مساجد التراويح القريبة منك',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: const Color(0xFFEBE4D2), fontWeight: FontWeight.w500, letterSpacing: 0.2,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ]),
                  ),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 36),
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (_, _) => Container(
                      width: 112, height: 3,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: _progress.value.clamp(0.08, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [gold, goldLight]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
