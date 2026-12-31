import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';

class MosqueDetailsSliverHeader extends StatelessWidget {
  final bool isSaved;
  final bool isTogglingSave;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;

  const MosqueDetailsSliverHeader({
    super.key,
    required this.isSaved,
    required this.isTogglingSave,
    required this.onToggleSave,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SliverAppBar(
      expandedHeight: 190,
      pinned: true,
      backgroundColor: const Color(0xFF0E1D30),
      leading: const WassalBackButton(onDark: true),
      leadingWidth: 56,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          tooltip: isSaved ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
          onPressed: isTogglingSave ? null : onToggleSave,
          icon: Icon(
            isSaved ? Icons.favorite_rounded : LucideIcons.heart,
            color: isSaved ? Colors.redAccent : Colors.white,
          ),
        ),
        IconButton(
          tooltip: 'مشاركة',
          onPressed: onShare,
          icon: const Icon(LucideIcons.share2, color: Colors.white),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF0E1D30), Color(0xFF1B3350)],
                ),
              ),
            ),
            IslamicPatternBackground(
              lineColor: palette.gold,
              opacity: 0.12,
              cellSize: 52,
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.gold.withValues(alpha: 0.16),
                    border: Border.all(
                      color: palette.gold.withValues(alpha: 0.55),
                      width: 1.6,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.landmark,
                    size: 36,
                    color: palette.gold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
