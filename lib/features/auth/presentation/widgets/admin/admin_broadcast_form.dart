import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_broadcast_preview.dart';

class AdminBroadcastForm extends StatefulWidget {
  final BuildContext parentContext;
  final FirebaseFirestore firestore;
  final ScrollController scrollCtrl;

  const AdminBroadcastForm({
    super.key,
    required this.parentContext,
    required this.firestore,
    required this.scrollCtrl,
  });

  @override
  State<AdminBroadcastForm> createState() => _AdminBroadcastFormState();
}

class _AdminBroadcastFormState extends State<AdminBroadcastForm> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  bool _isSending = false;
  bool _hasPopped = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _titleCtrl.text.trim();
    final b = _bodyCtrl.text.trim();
    if (t.length < 2 || b.length < 3) {
      ErrorHandler.showErrorSnackBar(context, 'أدخل عنواناً ونصاً واضحين');
      return;
    }
    setState(() => _isSending = true);
    try {
      await widget.firestore.collection('announcements').add({
        'title': t,
        'body': b,
        'audience': 'all',
        'topic': 'wassal_all',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (_hasPopped) return;
      _hasPopped = true;
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.parentContext.mounted) {
          ErrorHandler.showSuccessSnackBar(
            widget.parentContext,
            'تم نشر الإشعار للجميع بنجاح',
          );
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    return SingleChildScrollView(
      controller: widget.scrollCtrl,
      padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: palette.goldSoft, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Icon(LucideIcons.users, size: 16, color: palette.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'الجمهور: جميع مستخدمي التطبيق (مسجلين وغير مسجلين)',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleCtrl,
            maxLength: 80,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'عنوان الإشعار',
              hintText: 'مثال: إضافة مساجد جديدة في رمضان',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            maxLines: 3,
            maxLength: 300,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'نص الرسالة',
              hintText: 'اكتب رسالة مختصرة وواضحة للجميع...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 8),
          if (title.isNotEmpty || body.isNotEmpty)
            AdminBroadcastPreview(title: title, body: body),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSending ? null : _send,
              icon: _isSending
                  ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(LucideIcons.send, size: 17),
              label: Text(_isSending ? 'جاري النشر...' : 'إرسال للجميع الآن'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'يظهر الإشعار فوراً داخل التطبيق لكل المستخدمين (مسجلين وغير مسجلين). لوصوله في الخلفية والتطبيق مغلق يلزم ربط خادم الإشعارات المجاني.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }
}
