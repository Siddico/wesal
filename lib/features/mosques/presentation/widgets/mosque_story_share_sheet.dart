import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/story_share/mosque_story_card_preview.dart';
import 'package:wassal/features/mosques/presentation/widgets/story_share/mosque_story_share_utils.dart';

/// Sleek share sheet with live luxury Story card preview (image/text/copy).
Future<void> showMosqueShareSheet(BuildContext context, MosqueEntity mosque) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _MosqueStoryShareSheet(mosque: mosque),
  );
}

class _MosqueStoryShareSheet extends StatefulWidget {
  final MosqueEntity mosque;
  const _MosqueStoryShareSheet({required this.mosque});
  @override
  State<_MosqueStoryShareSheet> createState() => _MosqueStoryShareSheetState();
}

class _MosqueStoryShareSheetState extends State<_MosqueStoryShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isSharingImage = false;
  bool _isSharingText = false;

  Future<void> _copyFallback(String message) async {
    await copyMosqueShareText(widget.mosque);
    if (!mounted) return;
    Navigator.pop(context);
    ErrorHandler.showSuccessSnackBar(context, message);
  }

  Future<void> _shareAsStoryImage() async {
    if (_isSharingImage) return;
    setState(() => _isSharingImage = true);
    try {
      final fallback = await captureAndShareStoryImage(
        cardKey: _cardKey,
        mosque: widget.mosque,
        origin: computeShareOrigin(context),
      );
      if (fallback != null) {
        await _copyFallback(fallback);
      } else if (mounted) {
        Navigator.pop(context);
      }
    } on MissingPluginException {
      await _copyFallback('تم نسخ التفاصيل — أعد تشغيل التطبيق لتفعيل المشاركة');
    } catch (_) {
      await _copyFallback('تم نسخ تفاصيل المسجد للمشاركة');
    } finally {
      if (mounted) setState(() => _isSharingImage = false);
    }
  }

  Future<void> _shareAsText() async {
    if (_isSharingText) return;
    setState(() => _isSharingText = true);
    try {
      await Share.share(
        buildMosqueShareText(widget.mosque),
        subject: 'مسجد ${widget.mosque.name}',
        sharePositionOrigin: computeShareOrigin(context),
      );
      if (mounted) Navigator.pop(context);
    } on MissingPluginException {
      await _copyFallback('تم نسخ التفاصيل — أعد تشغيل التطبيق لتفعيل المشاركة');
    } catch (_) {
      await _copyFallback('تم نسخ تفاصيل المسجد للمشاركة');
    } finally {
      if (mounted) setState(() => _isSharingText = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final busy = _isSharingImage || _isSharingText;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Text('مشاركة المسجد', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: RepaintBoundary(key: _cardKey, child: MosqueStoryCardPreview(mosque: widget.mosque)),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: busy ? null : _shareAsStoryImage,
              icon: _isSharingImage
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(LucideIcons.imageUp, size: 18),
              label: Text(_isSharingImage ? 'جاري تجهيز الصورة...' : 'مشاركة كصورة Story'),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : _shareAsText,
                icon: const Icon(LucideIcons.share2, size: 16),
                label: const Text('مشاركة نص ورابط'),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: busy ? null : () => _copyFallback('تم نسخ تفاصيل المسجد'),
              icon: const Icon(LucideIcons.copy, size: 16),
              label: const Text('نسخ'),
            ),
          ]),
        ],
      ),
    );
  }
}
