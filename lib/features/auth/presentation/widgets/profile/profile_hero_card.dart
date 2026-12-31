import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/core/widgets/user_avatar.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

class ProfileHeroCard extends StatelessWidget {
  final UserEntity user;
  const ProfileHeroCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF0E1D30), Color(0xFF1B3350)],
          ),
        ),
        child: IslamicPatternBackground(
          lineColor: palette.gold,
          opacity: 0.1,
          cellSize: 48,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                UserAvatar(photoUrl: user.photoUrl, radius: 42),
                const SizedBox(height: 14),
                Text(user.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
                if (user.email != null) ...[
                  const SizedBox(height: 4),
                  Text(user.email!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                ],
                if (user.phone != null) ...[
                  const SizedBox(height: 2),
                  Text(user.phone!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                ],
                if (user.role == UserRole.admin) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: palette.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.gold),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(LucideIcons.shieldCheck, color: palette.gold, size: 15),
                      const SizedBox(width: 6),
                      Text('مدير النظام', style: TextStyle(color: palette.gold, fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
