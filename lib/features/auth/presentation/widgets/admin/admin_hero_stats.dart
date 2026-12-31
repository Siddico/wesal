import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_hero_header.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';

class AdminHeroStats extends StatelessWidget {
  final Future<AdminStats> statsFuture;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenUsers;

  const AdminHeroStats({
    super.key,
    required this.statsFuture,
    required this.onSelectTab,
    required this.onOpenReports,
    required this.onOpenUsers,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FutureBuilder<AdminStats>(
      future: statsFuture,
      builder: (context, snapshot) {
        final stats = snapshot.data ?? const AdminStats();
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF18304D), Color(0xFF0B1829)],
                ),
              ),
              child: IslamicPatternBackground(
                lineColor: palette.gold,
                opacity: 0.09,
                cellSize: 44,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      AdminHeroHeader(
                        stats: stats,
                        isLoading: isLoading,
                        onOpenReports: onOpenReports,
                        onOpenUsers: onOpenUsers,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          AdminHeroStatTile(
                            value: '${stats.pending}',
                            label: 'معلقة',
                            highlightColor: palette.goldLight,
                            onTap: () => onSelectTab(0),
                          ),
                          const SizedBox(width: 7),
                          AdminHeroStatTile(
                            value: '${stats.approved}',
                            label: 'منشورة',
                            highlightColor: const Color(0xFF4ADE80),
                            onTap: () => onSelectTab(1),
                          ),
                          const SizedBox(width: 7),
                          AdminHeroStatTile(
                            value: '${stats.hidden}',
                            label: 'مخفية',
                            highlightColor: const Color(0xFFFBBF24),
                            onTap: () => onSelectTab(2),
                          ),
                          const SizedBox(width: 7),
                          AdminHeroStatTile(
                            value: '${stats.rejected}',
                            label: 'مرفوضة',
                            highlightColor: const Color(0xFFF87171),
                            onTap: () => onSelectTab(3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
