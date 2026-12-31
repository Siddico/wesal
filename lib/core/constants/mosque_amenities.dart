import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MosqueAmenityItem {
  final String key;
  final String label;
  final IconData icon;

  const MosqueAmenityItem({
    required this.key,
    required this.label,
    required this.icon,
  });
}

class MosqueAmenities {
  static const List<MosqueAmenityItem> all = [
    MosqueAmenityItem(
      key: 'women',
      label: 'مصلى نساء',
      icon: LucideIcons.users,
    ),
    MosqueAmenityItem(
      key: 'ac',
      label: 'تكييف',
      icon: LucideIcons.snowflake,
    ),
    MosqueAmenityItem(
      key: 'parking',
      label: 'مواقف سيارات',
      icon: LucideIcons.car,
    ),
    MosqueAmenityItem(
      key: 'wudu',
      label: 'وضوء',
      icon: LucideIcons.droplets,
    ),
    MosqueAmenityItem(
      key: 'accessible',
      label: 'ذوي الهمم',
      icon: LucideIcons.accessibility,
    ),
    MosqueAmenityItem(
      key: 'khatma',
      label: 'ختمة قرآن',
      icon: LucideIcons.bookOpen,
    ),
  ];

  static MosqueAmenityItem? byKey(String key) {
    for (final item in all) {
      if (item.key == key) return item;
    }
    return null;
  }

  /// Returns today's compact date key (`yyyyMMdd`) for nightly check-ins.
  static String todayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}$m$day';
  }
}
