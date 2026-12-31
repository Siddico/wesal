import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';

enum ToastTone { success, error, info }

class WassalToastWidget extends StatefulWidget {
  final String message;
  final ToastTone tone;
  final ThemeData theme;
  final VoidCallback onDismiss;

  const WassalToastWidget({
    super.key,
    required this.message,
    required this.tone,
    required this.theme,
    required this.onDismiss,
  });

  @override
  State<WassalToastWidget> createState() => _WassalToastWidgetState();
}

class _WassalToastWidgetState extends State<WassalToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _slide = Tween<Offset>(begin: const Offset(0, -0.6), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.theme.extension<WassalPalette>() ?? WassalPalette.light;
    final (accent, bgIcon, icon) = switch (widget.tone) {
      ToastTone.success => (palette.success, palette.successSoft, LucideIcons.circleCheck),
      ToastTone.error => (palette.danger, palette.dangerSoft, LucideIcons.circleAlert),
      ToastTone.info => (palette.gold, palette.goldSoft, LucideIcons.info),
    };

    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 16,
      right: 16,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: Colors.transparent,
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: GestureDetector(
                    onTap: widget.onDismiss,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.1),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 18, offset: const Offset(0, 6))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(color: bgIcon, borderRadius: BorderRadius.circular(10)),
                            child: Icon(icon, size: 18, color: accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.message,
                              style: widget.theme.textTheme.bodySmall?.copyWith(color: palette.textPrimary, fontWeight: FontWeight.w600, height: 1.35),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(LucideIcons.x, size: 16, color: palette.textHint),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
