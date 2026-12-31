import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

Future<void> showAdminQuickEditSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
  required String mosqueId,
  required Map<String, dynamic> data,
  required DuaRepetition initialDua,
}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _QuickEditSheetBody(
        parentContext: context, firestore: firestore, mosqueId: mosqueId, data: data, initialDua: initialDua,
      ),
    );

class _QuickEditSheetBody extends StatefulWidget {
  final BuildContext parentContext;
  final FirebaseFirestore firestore;
  final String mosqueId;
  final Map<String, dynamic> data;
  final DuaRepetition initialDua;

  const _QuickEditSheetBody({
    required this.parentContext, required this.firestore, required this.mosqueId,
    required this.data, required this.initialDua,
  });

  @override
  State<_QuickEditSheetBody> createState() => _QuickEditSheetBodyState();
}

class _QuickEditSheetBodyState extends State<_QuickEditSheetBody> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _addrCtrl;
  late final TextEditingController _notesCtrl;
  late DuaRepetition _dua;
  bool _isSaving = false;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.data['name'] as String? ?? '');
    _cityCtrl = TextEditingController(text: widget.data['city'] as String? ?? '');
    _addrCtrl = TextEditingController(text: widget.data['detailedAddress'] as String? ?? '');
    _notesCtrl = TextEditingController(text: widget.data['notes'] as String? ?? '');
    _dua = widget.initialDua;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _addrCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    if (name.length < 3 || city.length < 2) {
      ErrorHandler.showErrorSnackBar(context, 'الاسم والمدينة مطلوبان');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.firestore.collection('mosques').doc(widget.mosqueId).update({
        'name': name,
        'city': city,
        'detailedAddress': _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        'duaRepetition': _dua.name,
        'repeatedDua': _dua != DuaRepetition.never,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (_hasPopped) return;
      _hasPopped = true;
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.parentContext.mounted) {
          ErrorHandler.showSuccessSnackBar(widget.parentContext, 'تم حفظ التعديلات بنجاح');
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            Text('تعديل سريع للمسجد', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'اسم المسجد')),
            const SizedBox(height: 10),
            TextField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'المدينة')),
            const SizedBox(height: 10),
            TextField(controller: _addrCtrl, decoration: const InputDecoration(labelText: 'العنوان التفصيلي')),
            const SizedBox(height: 10),
            SegmentedButton<DuaRepetition>(
              segments: const [
                ButtonSegment(value: DuaRepetition.always, label: Text('دائماً')),
                ButtonSegment(value: DuaRepetition.sometimes, label: Text('أحياناً')),
                ButtonSegment(value: DuaRepetition.never, label: Text('لا يدعو')),
              ],
              selected: {_dua},
              onSelectionChanged: (sel) => setState(() => _dua = sel.first),
            ),
            const SizedBox(height: 10),
            TextField(controller: _notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'ملاحظات')),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(LucideIcons.check, size: 17),
              label: const Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}
