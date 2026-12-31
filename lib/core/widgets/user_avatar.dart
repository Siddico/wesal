import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Renders a user avatar from:
/// - `Uint8List` preview bytes (unsaved pick in EditProfilePage),
/// - `data:image/...;base64,...` inline compressed avatar (Spark-free plan),
/// - `https://...` URL (Google Sign-In / future CDN upload), or
/// - a clean glass fallback icon.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final Uint8List? previewBytes;
  final double radius;
  final bool showGoldBorder;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.previewBytes,
    this.radius = 28,
    this.showGoldBorder = true,
    this.onTap,
  });

  static ImageProvider? imageProviderFor(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    if (trimmed.startsWith('data:image/')) {
      final commaIdx = trimmed.indexOf(',');
      if (commaIdx == -1 || commaIdx + 1 >= trimmed.length) return null;
      try {
        final bytes = base64Decode(trimmed.substring(commaIdx + 1));
        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ImageProvider? provider = previewBytes != null
        ? MemoryImage(previewBytes!)
        : imageProviderFor(photoUrl);

    final avatar = Container(
      padding: showGoldBorder ? const EdgeInsets.all(2.5) : EdgeInsets.zero,
      decoration: showGoldBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.goldLight,
                  palette.gold,
                  palette.gold.withValues(alpha: 0.55),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.gold.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: context.isDark
            ? const Color(0xFF142438)
            : palette.brandSoft,
        backgroundImage: provider,
        onBackgroundImageError: provider is NetworkImage ? (_, _) {} : null,
        child: provider == null
            ? Icon(
                LucideIcons.user,
                size: radius * 0.82,
                color: palette.gold,
              )
            : null,
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}
