import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/core/widgets/user_avatar.dart';

const int maxProfileAvatarBytes = 32 * 1024;

Future<({Uint8List bytes, String dataUrl})?> pickCompressedAvatar(
  BuildContext context,
  ImagePicker picker,
  ImageSource source,
) async {
  try {
    final file = await picker.pickImage(source: source, maxWidth: 192, maxHeight: 192, imageQuality: 55);
    if (file == null || !context.mounted) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > maxProfileAvatarBytes) {
      if (context.mounted) ErrorHandler.showErrorSnackBar(context, 'حجم الصورة كبير، اختر صورة أبسط أو أقل حجماً');
      return null;
    }
    return (bytes: bytes, dataUrl: 'data:image/jpeg;base64,${base64Encode(bytes)}');
  } on MissingPluginException {
    if (context.mounted) ErrorHandler.showErrorSnackBar(context, 'أعد تشغيل التطبيق بالكامل (flutter run) لتفعيل اختيار الصور');
  } on PlatformException catch (e) {
    if (kDebugMode) debugPrint('ImagePicker PlatformException: ${e.code} - ${e.message}');
    if (context.mounted) {
      final msg = switch (e.code) {
        'camera_access_denied' || 'photo_access_denied' => 'اسمح للتطبيق بالوصول من إعدادات الهاتف ثم حاول مجدداً',
        'no_available_camera' => 'لا توجد كاميرا متاحة على هذا الجهاز',
        'already_active' => 'انتظر لحظة وحاول مرة أخرى',
        _ => 'تعذر فتح ${source == ImageSource.camera ? 'الكاميرا' : 'المعرض'}. حاول مرة أخرى.',
      };
      ErrorHandler.showErrorSnackBar(context, msg);
    }
  } catch (e) {
    if (kDebugMode) debugPrint('ImagePicker error: $e');
    if (context.mounted) ErrorHandler.showErrorSnackBar(context, 'تعذر اختيار الصورة. حاول مرة أخرى.');
  }
  return null;
}

void showAvatarOptionsSheet({
  required BuildContext context,
  required bool hasAnyPhoto,
  required ValueChanged<ImageSource> onPickSource,
  required VoidCallback onRemove,
}) {
  final palette = context.palette;
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sc) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)))),
        Text('الصورة الشخصية', style: Theme.of(sc).textTheme.titleMedium),
        const SizedBox(height: 12),
        ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), leading: Icon(LucideIcons.image, color: palette.brand), title: const Text('اختيار من المعرض'), onTap: () { Navigator.pop(sc); onPickSource(ImageSource.gallery); }),
        ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), leading: Icon(LucideIcons.camera, color: palette.brand), title: const Text('التقاط صورة'), onTap: () { Navigator.pop(sc); onPickSource(ImageSource.camera); }),
        if (hasAnyPhoto)
          ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), leading: Icon(LucideIcons.trash2, color: palette.danger), title: Text('إزالة الصورة', style: TextStyle(color: palette.danger)), onTap: () { Navigator.pop(sc); onRemove(); }),
      ]),
    ),
  );
}

class EditProfileAvatarPicker extends StatelessWidget {
  final String? effectivePhoto;
  final Uint8List? previewBytes;
  final bool isLoading;
  final VoidCallback onTap;

  const EditProfileAvatarPicker({super.key, required this.effectivePhoto, required this.previewBytes, required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(children: [
      Center(
        child: Stack(clipBehavior: Clip.none, children: [
          UserAvatar(photoUrl: effectivePhoto, previewBytes: previewBytes, radius: 52, onTap: isLoading ? null : onTap),
          PositionedDirectional(
            bottom: 2, end: 2,
            child: GestureDetector(
              onTap: isLoading ? null : onTap,
              child: GlassIconBadge(
                icon: LucideIcons.camera,
                color: context.isDark ? palette.gold : const Color(0xFF0E1D30),
                iconColor: context.isDark ? const Color(0xFF08111D) : palette.goldLight,
                size: 36, iconSize: 16, radius: 18, filled: true,
              ),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      Center(child: TextButton(onPressed: isLoading ? null : onTap, child: const Text('تغيير الصورة الشخصية'))),
    ]);
  }
}
