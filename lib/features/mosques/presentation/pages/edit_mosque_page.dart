import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/geohash.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/map_picker_page.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/edit_mosque_form_body.dart';

class EditMosquePage extends StatefulWidget {
  final String mosqueId;
  const EditMosquePage({super.key, required this.mosqueId});
  @override
  State<EditMosquePage> createState() => _EditMosquePageState();
}

class _EditMosquePageState extends State<EditMosquePage> {
  final _repo = getIt<MosqueRepository>();
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();

  bool _isLoading = true, _isSaving = false;
  DuaRepetition _dua = DuaRepetition.never;
  int? _rakahCount;
  final Set<String> _amenities = {};
  double? _lat, _lng;
  String? _formattedAddress;
  MosqueEntity? _mosque;

  @override
  void initState() {
    super.initState();
    _loadMosque();
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _cityCtrl.dispose(); _notesCtrl.dispose(); _addrCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMosque() async {
    final res = await _repo.getMosqueDetails(widget.mosqueId);
    if (!mounted) return;
    res.fold(
      (f) { ErrorHandler.showErrorSnackBar(context, f.message); context.pop(); },
      (m) => setState(() {
        _mosque = m;
        _nameCtrl.text = m.name; _cityCtrl.text = m.city;
        _notesCtrl.text = m.notes ?? ''; _addrCtrl.text = m.detailedAddress ?? '';
        _dua = m.duaRepetition; _rakahCount = m.rakahCount;
        _amenities..clear()..addAll(m.amenities);
        _lat = m.latitude; _lng = m.longitude; _formattedAddress = m.formattedAddress;
        _isLoading = false;
      }),
    );
  }

  Future<void> _confirmUpdate() async {
    if (_formKey.currentState?.validate() != true) return;
    if (!LocationService.isValidCoordinate(_lat, _lng) || _mosque == null) {
      ErrorHandler.showErrorSnackBar(context, 'يرجى تحديد موقع صحيح للمسجد من الخريطة');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (dc) => AlertDialog(
        title: const Text('حفظ التعديلات'),
        content: const Text('سيُعاد المسجد للمراجعة قبل النشر.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(dc, true), child: const Text('تأكيد')),
        ],
      ),
    );
    if (ok == true && mounted) await _updateMosque();
  }

  Future<void> _updateMosque() async {
    setState(() => _isSaving = true);
    final updated = _mosque!.copyWith(
      id: widget.mosqueId, name: _nameCtrl.text.trim(), city: _cityCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      detailedAddress: _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
      formattedAddress: _formattedAddress, duaRepetition: _dua, repeatedDua: _dua != DuaRepetition.never,
      rakahCount: _rakahCount, amenities: _amenities.toList(),
      latitude: _lat!, longitude: _lng!, location: GeoPoint(_lat!, _lng!),
      geohash: GeoHash.encode(_lat!, _lng!), updatedAt: DateTime.now(), status: MosqueStatus.pending,
    );
    final res = await _repo.updateMosque(updated);
    if (!mounted) return;
    setState(() => _isSaving = false);
    res.fold(
      (f) => ErrorHandler.showErrorSnackBar(context, f.message),
      (_) {
        ErrorHandler.showSuccessSnackBar(context, 'تم تحديث المسجد بنجاح وسيتم مراجعته من الإدارة');
        Future.delayed(const Duration(milliseconds: 500), () { if (mounted) context.pop(); });
      },
    );
  }

  Future<void> _openMapPicker() async {
    final res = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(builder: (_) => MapPickerPage(initialLatitude: _lat ?? 24.7136, initialLongitude: _lng ?? 46.6753)),
    );
    if (res == null || !mounted) return;
    setState(() {
      _lat = res.latitude; _lng = res.longitude;
      _formattedAddress = res.formattedAddress ?? _formattedAddress;
      if (_cityCtrl.text.trim().isEmpty && res.city?.isNotEmpty == true) _cityCtrl.text = res.city!;
    });
    ErrorHandler.showSuccessSnackBar(context, 'تم تحديد الموقع بنجاح');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('تعديل المسجد')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: EditMosqueFormBody(
                formKey: _formKey, mosque: _mosque, nameController: _nameCtrl,
                cityController: _cityCtrl, detailedAddressController: _addrCtrl, notesController: _notesCtrl,
                latitude: _lat, longitude: _lng, formattedAddress: _formattedAddress,
                duaRepetition: _dua, rakahCount: _rakahCount, selectedAmenities: _amenities,
                isSaving: _isSaving, onPickLocation: _openMapPicker,
                onDuaChanged: (d) => setState(() => _dua = d),
                onRakahChanged: (r) => setState(() => _rakahCount = r),
                onAmenityToggled: (k, on) => setState(() { if (on) { _amenities.add(k); } else { _amenities.remove(k); } }),
                onSave: _confirmUpdate,
              ),
            ),
    );
  }
}
