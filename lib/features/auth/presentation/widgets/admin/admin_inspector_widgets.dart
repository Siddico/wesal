import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class AdminInspectorStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final WassalPalette palette;

  const AdminInspectorStat({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassSurface(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.1)),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class AdminMetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final WassalPalette palette;

  const AdminMetaRow({super.key, required this.icon, required this.text, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 13, color: palette.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

class AdminInspectorLocationCard extends StatelessWidget {
  final BuildContext hostContext;
  final Map<String, dynamic> data;

  const AdminInspectorLocationCard({super.key, required this.hostContext, required this.data});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final formattedAddress = data['formattedAddress'] as String?;
    final detailedAddress = data['detailedAddress'] as String?;
    final notes = data['notes'] as String?;
    final rejectionReason = data['rejectionReason'] as String?;
    final location = data['location'] as GeoPoint?;

    return GlassSurface(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (formattedAddress != null && formattedAddress.trim().isNotEmpty)
            AdminMetaRow(icon: LucideIcons.mapPin, text: formattedAddress.trim(), palette: palette),
          if (detailedAddress != null && detailedAddress.trim().isNotEmpty)
            AdminMetaRow(icon: LucideIcons.signpost, text: detailedAddress.trim(), palette: palette),
          if (location != null)
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}'));
                ErrorHandler.showSuccessSnackBar(hostContext, 'تم نسخ الإحداثيات');
              },
              child: AdminMetaRow(
                icon: LucideIcons.compass,
                text: '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)} (اضغط للنسخ)',
                palette: palette,
              ),
            ),
          if (notes != null && notes.trim().isNotEmpty)
            AdminMetaRow(icon: LucideIcons.messageSquareText, text: notes.trim(), palette: palette),
          if (rejectionReason != null && rejectionReason.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('سبب الرفض: ${rejectionReason.trim()}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.danger)),
            ),
        ],
      ),
    );
  }
}
