import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Anchored obsidian-glass editorial panel with gradient CTA and hairline features.
class OnboardingGlassPanel extends StatefulWidget {
  final Color gold;
  final VoidCallback onExplore;
  final VoidCallback onLogin;

  const OnboardingGlassPanel({super.key, required this.gold, required this.onExplore, required this.onLogin});

  @override
  State<OnboardingGlassPanel> createState() => _OnboardingGlassPanelState();
}

class _OnboardingGlassPanelState extends State<OnboardingGlassPanel> {
  late final TapGestureRecognizer _loginTap;

  @override
  void initState() { super.initState(); _loginTap = TapGestureRecognizer()..onTap = widget.onLogin; }
  @override
  void dispose() { _loginTap.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    const goldLight = Color(0xFFEBD49B);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final t = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 26, 24, bottomInset + 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0E2036).withValues(alpha: 0.90), const Color(0xFF07111F).withValues(alpha: 0.98)],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
        border: Border(top: BorderSide(color: goldLight.withValues(alpha: 0.28), width: 1.1)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.42), blurRadius: 30, offset: const Offset(0, -10))],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: widget.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: widget.gold.withValues(alpha: 0.30)),
                ),
                child: Text('رفيقك في ليالي رمضان', style: t.labelSmall?.copyWith(color: goldLight, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 15),
              Text('أقرب مساجد التراويح\nبين يديك', textAlign: TextAlign.center, style: t.displaySmall?.copyWith(color: Colors.white, fontSize: 24, height: 1.32)),
              const SizedBox(height: 10),
              Text(
                'اكتشف المساجد التي يدعو فيها الإمام بتزويج الشباب، بتجربة هادئة وموثّقة من المصلّين.',
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.72), height: 1.65),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.045),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
                ),
                child: Row(
                  children: [
                    const _MiniFeature(icon: LucideIcons.map, label: 'خريطة حية', color: goldLight),
                    Container(width: 1, height: 24, color: Colors.white.withValues(alpha: 0.12)),
                    const _MiniFeature(icon: LucideIcons.badgeCheck, label: 'توثيق مجتمعي', color: goldLight),
                    Container(width: 1, height: 24, color: Colors.white.withValues(alpha: 0.12)),
                    const _MiniFeature(icon: LucideIcons.share2, label: 'بطاقة Story', color: goldLight),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFC4A157), Color(0xFFE7CC88)]),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: const Color(0xFFC6A45B).withValues(alpha: 0.34), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: widget.onExplore,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.compass, size: 19, color: Color(0xFF0A1728)),
                        SizedBox(width: 8),
                        Text('ابدأ الاستكشاف', style: TextStyle(color: Color(0xFF0A1728), fontSize: 15.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  text: 'لديّ حساب بالفعل؟ ',
                  style: t.bodySmall?.copyWith(color: Colors.white60),
                  children: [
                    TextSpan(text: 'تسجيل الدخول', recognizer: _loginTap, style: t.bodySmall?.copyWith(color: goldLight, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MiniFeature({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 5),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.88), fontSize: 10.5)),
        ]),
      );
}
