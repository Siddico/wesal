import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/core/widgets/user_avatar.dart';

class AdminInspectorHostCard extends StatelessWidget {
  final FirebaseFirestore firestore;
  final String createdBy;
  final String? fallbackName;

  const AdminInspectorHostCard({
    super.key,
    required this.firestore,
    required this.createdBy,
    this.fallbackName,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: firestore.collection('users').doc(createdBy).get(),
      builder: (_, userSnap) {
        final u = userSnap.data?.data();
        final uName = (u?['name'] as String?) ?? fallbackName ?? 'عضو غير معروف';
        final uEmail = u?['email'] as String?;
        final uPhone = u?['phone'] as String?;
        final uCity = u?['city'] as String?;
        final uPhoto = u?['photoUrl'] as String?;
        final meta = [
          if (uPhone != null && uPhone.isNotEmpty) uPhone,
          if (uCity != null && uCity.isNotEmpty) uCity,
        ].join(' • ');

        return GlassSurface(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(13),
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              UserAvatar(photoUrl: uPhoto, radius: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أضافه: $uName',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (uEmail != null && uEmail.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(uEmail, style: Theme.of(context).textTheme.bodySmall),
                    ],
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: palette.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
