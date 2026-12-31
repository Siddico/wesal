import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/map_picker_page.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_bloc.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/add_mosque_footer.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/add_mosque_form_fields.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_alerts_controller.dart';

class AddMosquePage extends StatefulWidget {
  const AddMosquePage({super.key});
  @override
  State<AddMosquePage> createState() => _AddMosquePageState();
}

class _AddMosquePageState extends State<AddMosquePage> {
  final _formKey = GlobalKey<FormState>();
  final _repo = getIt<MosqueRepository>();
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();

  DuaRepetition _dua = DuaRepetition.always;
  int? _rakahCount;
  final Set<String> _amenities = {};
  double _lat = 30.0444, _lng = 31.2357;
  String? _formattedAddress;
  bool _hasPickedLocation = false, _isCheckingDuplicate = false;

  bool get _isSuperAdmin =>
      FirebaseAuth.instance.currentUser?.uid == HomeAlertsController.superAdminUid;

  @override
  void initState() { super.initState(); _prefillLocation(); }
  @override
  void dispose() {
    _nameCtrl.dispose(); _cityCtrl.dispose(); _notesCtrl.dispose(); _addrCtrl.dispose();
    super.dispose();
  }

  Future<void> _prefillLocation() async {
    final last = await LocationService().getLastKnownValidPosition();
    if (!mounted || last == null || _hasPickedLocation) return;
    setState(() { _lat = last.latitude; _lng = last.longitude; });
  }

  Future<void> _openMapPicker() async {
    final res = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(builder: (_) => MapPickerPage(initialLatitude: _lat, initialLongitude: _lng)),
    );
    if (res == null || !mounted) return;
    setState(() {
      _lat = res.latitude; _lng = res.longitude;
      _formattedAddress = res.formattedAddress; _hasPickedLocation = true;
      if (_cityCtrl.text.trim().isEmpty && res.city?.isNotEmpty == true) _cityCtrl.text = res.city!;
    });
    ErrorHandler.showSuccessSnackBar(context, 'تم تحديد الموقع بنجاح');
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) { ErrorHandler.showErrorSnackBar(context, 'يرجى استكمال الحقول المطلوبة'); return; }
    if (!_hasPickedLocation || !LocationService.isValidCoordinate(_lat, _lng)) { ErrorHandler.showErrorSnackBar(context, 'يرجى تحديد موقع المسجد من الخريطة أولاً'); return; }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { ErrorHandler.showErrorSnackBar(context, 'يجب تسجيل الدخول لإضافة مسجد'); return; }
    setState(() => _isCheckingDuplicate = true);
    final dupRes = await _repo.findNearbyDuplicate(_lat, _lng, radiusMeters: 75);
    if (!mounted) return;
    setState(() => _isCheckingDuplicate = false);
    final dup = dupRes.fold((_) => null, (m) => m);
    if (dup != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dc) => AlertDialog(
          title: const Text('مسجد قريب مسجّل'),
          content: Text('يوجد «${dup.name}» بالقرب من هذا الموقع.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () => Navigator.pop(dc, true), child: const Text('متابعة')),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final auth = context.read<AuthBloc>().state;
    final creator = auth is AuthAuthenticated ? auth.user.name : (user.displayName ?? 'مستخدم');
    context.read<MosqueBloc>().add(AddMosqueEvent(
      name: _nameCtrl.text.trim(), city: _cityCtrl.text.trim(), latitude: _lat, longitude: _lng,
      repeatedDua: _dua != DuaRepetition.never, duaRepetition: _dua, rakahCount: _rakahCount,
      amenities: _amenities.toList(), notes: _notesCtrl.text.trim(),
      detailedAddress: _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
      formattedAddress: _formattedAddress, userId: user.uid, creatorName: creator,
      publishImmediately: _isSuperAdmin,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text(AppStrings.addNewMosque)),
      body: BlocListener<MosqueBloc, MosqueState>(
        listener: (ctx, state) {
          if (state is MosqueAdded) {
            ErrorHandler.showSuccessSnackBar(ctx, _isSuperAdmin ? 'تم نشر المسجد مباشرة بنجاح' : 'تم إرسال المسجد للمراجعة — سيظهر بعد موافقة الإدارة');
            Future.delayed(const Duration(milliseconds: 500), () { if (ctx.mounted) ctx.pop(true); });
          } else if (state is MosqueError) { ErrorHandler.showErrorSnackBar(ctx, state.message); }
        },
        child: Column(children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: AddMosqueFormFields(
                    formKey: _formKey, nameController: _nameCtrl, cityController: _cityCtrl,
                    detailedAddressController: _addrCtrl, notesController: _notesCtrl,
                    hasPickedLocation: _hasPickedLocation, latitude: _lat, longitude: _lng,
                    formattedAddress: _formattedAddress, onPickLocation: _openMapPicker,
                    duaRepetition: _dua, onDuaChanged: (d) => setState(() => _dua = d),
                    rakahCount: _rakahCount, onRakahChanged: (r) => setState(() => _rakahCount = r),
                    selectedAmenities: _amenities,
                    onAmenityToggled: (k, on) => setState(() { if (on) { _amenities.add(k); } else { _amenities.remove(k); } }),
                  ),
                ),
              ),
            ),
          ),
          AddMosqueStickyFooter(isCheckingDuplicate: _isCheckingDuplicate, isSuperAdmin: _isSuperAdmin, onSubmit: _submit),
        ]),
      ),
    );
  }
}
