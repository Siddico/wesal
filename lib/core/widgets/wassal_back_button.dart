import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Sleek iOS-style back button that automatically flips direction in RTL/LTR
/// and adapts cleanly to Light, Dark, and dark-Hero overlay surfaces.
class WassalBackButton extends StatelessWidget {
  final bool onDark;
  final VoidCallback? onPressed;

  const WassalBackButton({
    super.key,
    this.onDark = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = onDark
        ? Colors.black.withValues(alpha: 0.34)
        : palette.surface;
    final border = onDark
        ? Colors.white.withValues(alpha: 0.24)
        : palette.border;
    final fg = onDark ? Colors.white : palette.textPrimary;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 10),
      child: Center(
        child: Material(
          color: bg,
          shape: CircleBorder(side: BorderSide(color: border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
