import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/add_mosque_location_preview.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/mosque_amenities_selector.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/mosque_form_sections.dart';

class AddMosqueFormFields extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController cityController;
  final TextEditingController detailedAddressController;
  final TextEditingController notesController;
  final bool hasPickedLocation;
  final double latitude;
  final double longitude;
  final String? formattedAddress;
  final VoidCallback onPickLocation;
  final DuaRepetition duaRepetition;
  final ValueChanged<DuaRepetition> onDuaChanged;
  final int? rakahCount;
  final ValueChanged<int?> onRakahChanged;
  final Set<String> selectedAmenities;
  final void Function(String key, bool selected) onAmenityToggled;

  const AddMosqueFormFields({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.cityController,
    required this.detailedAddressController,
    required this.notesController,
    required this.hasPickedLocation,
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    required this.onPickLocation,
    required this.duaRepetition,
    required this.onDuaChanged,
    required this.rakahCount,
    required this.onRakahChanged,
    required this.selectedAmenities,
    required this.onAmenityToggled,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MosqueFormSectionCard(
            icon: LucideIcons.landmark,
            title: 'بيانات المسجد',
            subtitle: 'اكتب الاسم المعروف به المسجد',
            child: TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: AppStrings.enterMosqueName,
                prefixIcon: Icon(LucideIcons.landmark, size: 18),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'يرجى إدخال اسم المسجد';
                if (v.trim().length < 3) return 'اسم المسجد يجب أن يكون 3 أحرف على الأقل';
                return null;
              },
            ),
          ),
          const SizedBox(height: 14),
          MosqueFormSectionCard(
            icon: LucideIcons.mapPin,
            title: 'الموقع على الخريطة',
            subtitle: 'حدد الموقع بدقة ليصل المصلّون بسهولة',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AddMosqueLocationPreview(
                  hasPickedLocation: hasPickedLocation,
                  latitude: latitude,
                  longitude: longitude,
                  formattedAddress: formattedAddress,
                  onTap: onPickLocation,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: cityController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.city,
                    hintText: AppStrings.enterCity,
                    prefixIcon: Icon(LucideIcons.building2, size: 18),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'يرجى إدخال المدينة';
                    if (v.trim().length < 2) return 'اسم المدينة يجب أن يكون حرفين على الأقل';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: detailedAddressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'علامة مميزة أو عنوان (اختياري)',
                    hintText: 'مثال: بجوار مدرسة أو شارع رئيسي',
                    prefixIcon: Icon(LucideIcons.signpost, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MosqueFormSectionCard(
            icon: LucideIcons.heartHandshake,
            title: AppStrings.repeatedDuaQuestion,
            subtitle: 'اختر حالة الدعاء في صلاة التراويح',
            accent: palette.gold,
            child: Row(
              children: [
                MosqueDuaOptionCard(label: 'دائماً', icon: LucideIcons.heartHandshake, selected: duaRepetition == DuaRepetition.always, activeColor: palette.gold, onTap: () => onDuaChanged(DuaRepetition.always)),
                const SizedBox(width: 8),
                MosqueDuaOptionCard(label: 'أحياناً', icon: LucideIcons.clock, selected: duaRepetition == DuaRepetition.sometimes, activeColor: palette.success, onTap: () => onDuaChanged(DuaRepetition.sometimes)),
                const SizedBox(width: 8),
                MosqueDuaOptionCard(label: 'لا يدعو', icon: LucideIcons.minusCircle, selected: duaRepetition == DuaRepetition.never, activeColor: palette.textSecondary, onTap: () => onDuaChanged(DuaRepetition.never)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MosqueFormSectionCard(
            icon: LucideIcons.slidersHorizontal,
            title: 'تفاصيل التراويح والمرافق',
            subtitle: 'اختياري — تساعد المصلّين والأسر',
            child: MosqueAmenitiesSelector(rakahCount: rakahCount, onRakahChanged: onRakahChanged, selectedAmenities: selectedAmenities, onAmenityToggled: onAmenityToggled),
          ),
          const SizedBox(height: 14),
          MosqueFormSectionCard(
            icon: LucideIcons.messageSquareText,
            title: 'ملاحظات إضافية',
            subtitle: 'اختياري — أي تفاصيل تفيد المصلّين',
            child: TextFormField(controller: notesController, maxLines: 3, decoration: const InputDecoration(hintText: AppStrings.enterNotes)),
          ),
        ],
      ),
    );
  }
}
