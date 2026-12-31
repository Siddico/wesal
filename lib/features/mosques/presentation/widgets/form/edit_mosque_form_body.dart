import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/mosque_amenities_selector.dart';

class EditMosqueFormBody extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final MosqueEntity? mosque;
  final TextEditingController nameController;
  final TextEditingController cityController;
  final TextEditingController detailedAddressController;
  final TextEditingController notesController;
  final double? latitude;
  final double? longitude;
  final String? formattedAddress;
  final DuaRepetition duaRepetition;
  final int? rakahCount;
  final Set<String> selectedAmenities;
  final bool isSaving;
  final VoidCallback onPickLocation;
  final ValueChanged<DuaRepetition> onDuaChanged;
  final ValueChanged<int?> onRakahChanged;
  final void Function(String key, bool selected) onAmenityToggled;
  final VoidCallback onSave;

  const EditMosqueFormBody({
    super.key,
    required this.formKey, required this.mosque, required this.nameController,
    required this.cityController, required this.detailedAddressController,
    required this.notesController, required this.latitude, required this.longitude,
    required this.formattedAddress, required this.duaRepetition, required this.rakahCount,
    required this.selectedAmenities, required this.isSaving, required this.onPickLocation,
    required this.onDuaChanged, required this.onRakahChanged,
    required this.onAmenityToggled, required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final t = Theme.of(context).textTheme;
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mosque?.status == MosqueStatus.rejected)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade300)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      mosque?.rejectionReason?.trim().isNotEmpty == true
                          ? 'تم رفض هذا المسجد: ${mosque!.rejectionReason}\nيمكنك تعديله وإعادة إرساله للمراجعة.'
                          : 'تم رفض هذا المسجد. يمكنك تعديله وإعادة إرساله للمراجعة.',
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ]),
              ),
            Text('اسم المسجد', style: t.titleMedium), const SizedBox(height: 8),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(hintText: 'أدخل اسم المسجد'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال اسم المسجد' : (v.trim().length < 3 ? 'اسم المسجد يجب أن يكون 3 أحرف على الأقل' : null),
            ),
            const SizedBox(height: 20),
            Text('المدينة', style: t.titleMedium), const SizedBox(height: 8),
            TextFormField(
              controller: cityController,
              decoration: const InputDecoration(hintText: 'أدخل المدينة'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال المدينة' : (v.trim().length < 2 ? 'اسم المدينة يجب أن يكون حرفين على الأقل' : null),
            ),
            const SizedBox(height: 20),
            Text('الموقع', style: t.titleMedium), const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: onPickLocation, icon: const Icon(Icons.map_outlined), label: const Text('اختيار الموقع من الخريطة'))),
            if (latitude != null && longitude != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity, padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(12), border: Border.all(color: palette.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (formattedAddress != null) ...[Text(formattedAddress!, style: t.bodyMedium), const SizedBox(height: 4)],
                  Text('${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}', style: t.bodySmall?.copyWith(color: palette.textSecondary)),
                ]),
              ),
            ],
            const SizedBox(height: 20),
            Text('العنوان التفصيلي (اختياري)', style: t.titleMedium), const SizedBox(height: 8),
            TextFormField(controller: detailedAddressController, maxLines: 2, decoration: const InputDecoration(hintText: 'مثال: بجوار مدرسة كذا - مدخل بجانب الصيدلية')),
            const SizedBox(height: 20),
            Text('حالة الدعاء بتزويج الشباب', style: t.titleMedium), const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<DuaRepetition>(
                segments: const [
                  ButtonSegment(value: DuaRepetition.always, label: Text('دائماً')),
                  ButtonSegment(value: DuaRepetition.sometimes, label: Text('أحياناً')),
                  ButtonSegment(value: DuaRepetition.never, label: Text('لا يدعو')),
                ],
                selected: {duaRepetition},
                onSelectionChanged: (sel) => onDuaChanged(sel.first),
              ),
            ),
            const SizedBox(height: 20),
            Text('تفاصيل التراويح والمرافق (اختياري)', style: t.titleMedium), const SizedBox(height: 8),
            MosqueAmenitiesSelector(rakahCount: rakahCount, onRakahChanged: onRakahChanged, selectedAmenities: selectedAmenities, onAmenityToggled: onAmenityToggled),
            const SizedBox(height: 20),
            Text('ملاحظات (اختياري)', style: t.titleMedium), const SizedBox(height: 8),
            TextFormField(controller: notesController, maxLines: 3, decoration: const InputDecoration(hintText: 'أضف ملاحظات إضافية')),
            const SizedBox(height: 28),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton(onPressed: isSaving ? null : onSave, child: isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('حفظ التعديلات'))),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton(
                onPressed: isSaving ? null : () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dc) => AlertDialog(
                      title: const Text('تأكيد الإلغاء'),
                      content: const Text('هل تريد إلغاء التعديلات والعودة؟'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('لا')),
                        ElevatedButton(onPressed: () => Navigator.pop(dc, true), child: const Text('نعم، إلغاء')),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) context.pop();
                },
                child: const Text('إلغاء التعديلات'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
