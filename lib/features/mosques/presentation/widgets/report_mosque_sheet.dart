import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/report/report_mosque_widgets.dart';

const _reportedPrefsKey = 'WASSAL_REPORTED_MOSQUES';

/// Bottom sheet allowing a signed-in user to report inaccurate mosque info.
Future<void> showReportMosqueSheet(BuildContext context, {required MosqueEntity mosque, required String userId, required String reporterName}) =>
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _ReportMosqueSheetBody(parentContext: context, mosque: mosque, userId: userId, reporterName: reporterName),
    );

class _ReportMosqueSheetBody extends StatefulWidget {
  final BuildContext parentContext;
  final MosqueEntity mosque;
  final String userId;
  final String reporterName;
  const _ReportMosqueSheetBody({required this.parentContext, required this.mosque, required this.userId, required this.reporterName});
  @override
  State<_ReportMosqueSheetBody> createState() => _ReportMosqueSheetBodyState();
}

class _ReportMosqueSheetBodyState extends State<_ReportMosqueSheetBody> {
  final _detailsController = TextEditingController();
  String? _selectedCategory;
  bool _isSubmitting = false, _hasPopped = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String _reportKey() => '${widget.userId}_${widget.mosque.id}';

  Future<void> _markReportedLocally() async {
    final prefs = getIt<SharedPreferences>();
    final saved = List<String>.from(prefs.getStringList(_reportedPrefsKey) ?? const []);
    final key = _reportKey();
    if (!saved.contains(key)) {
      saved.add(key);
      if (saved.length > 200) saved.removeAt(0);
      await prefs.setStringList(_reportedPrefsKey, saved);
    }
  }

  void _safePopAndToast(String message) {
    if (_hasPopped) return;
    _hasPopped = true;
    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.parentContext.mounted) ErrorHandler.showSuccessSnackBar(widget.parentContext, message);
    });
  }

  Future<void> _submit() async {
    final category = _selectedCategory;
    final details = _detailsController.text.trim();
    if (category == null && details.length < 3) {
      ErrorHandler.showErrorSnackBar(context, 'اختر سبب البلاغ أو اكتب تفاصيل واضحة');
      return;
    }
    if (category == 'أخرى' && details.length < 3) {
      ErrorHandler.showErrorSnackBar(context, 'يرجى كتابة سبب البلاغ في خانة التفاصيل');
      return;
    }
    if ((getIt<SharedPreferences>().getStringList(_reportedPrefsKey) ?? const []).contains(_reportKey())) {
      _safePopAndToast('أرسلت بلاغاً لهذا المسجد مسبقاً وهو قيد المراجعة');
      return;
    }
    final combined = [if (category?.isNotEmpty == true) category!, if (details.isNotEmpty) details].join(' — ');
    final safeReason = combined.length > 500 ? combined.substring(0, 500) : combined;
    setState(() => _isSubmitting = true);
    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'userId': widget.userId,
        'reporterName': widget.reporterName,
        'mosqueId': widget.mosque.id,
        'mosqueName': widget.mosque.name,
        'mosqueCity': widget.mosque.city,
        'category': category ?? 'أخرى',
        'reason': safeReason,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _markReportedLocally();
      _safePopAndToast('تم إرسال البلاغ، شكراً لحرصك');
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportMosqueHeader(mosqueName: widget.mosque.name),
          const SizedBox(height: 16),
          ReportMosqueCategoryChips(
            selectedCategory: _selectedCategory,
            enabled: !_isSubmitting,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _detailsController,
            maxLines: 3, maxLength: 400, enabled: !_isSubmitting,
            decoration: InputDecoration(
              labelText: 'تفاصيل إضافية (اختياري)',
              hintText: 'وضّح الخطأ لمساعدتنا في تصحيحه بسرعة...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(backgroundColor: palette.danger, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              icon: _isSubmitting ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(LucideIcons.send, size: 17),
              label: Text(_isSubmitting ? 'جاري الإرسال...' : 'إرسال البلاغ'),
            ),
          ),
        ],
      ),
    );
  }
}
