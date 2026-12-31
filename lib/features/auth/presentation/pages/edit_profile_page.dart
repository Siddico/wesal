import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/services/cloudinary_upload_service.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/edit_profile/edit_profile_avatar_picker.dart';
import 'package:wassal/features/auth/presentation/widgets/edit_profile/edit_profile_fields_card.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _uploader = CloudinaryUploadService();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  String? _currentPhotoUrl;
  Uint8List? _pickedPhotoBytes;
  bool _photoChanged = false, _photoRemoved = false, _isUploading = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      _fillFromState(state);
    } else {
      context.read<AuthBloc>().add(const GetCurrentUserEvent());
    }
  }

  void _fillFromState(AuthAuthenticated s) {
    _nameCtrl.text = s.user.name; _emailCtrl.text = s.user.email ?? '';
    _phoneCtrl.text = s.user.phone ?? ''; _cityCtrl.text = s.user.city ?? '';
    _currentPhotoUrl = s.user.photoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose(); _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final bytes = await pickCompressedAvatar(context, _picker, source);
    if (bytes == null || !mounted) return;
    setState(() { _pickedPhotoBytes = bytes; _photoChanged = true; _photoRemoved = false; });
  }

  void _showPhotoOptions() {
    final hasAny = _pickedPhotoBytes != null || (!_photoRemoved && _currentPhotoUrl?.trim().isNotEmpty == true);
    showAvatarOptionsSheet(
      context: context, hasAnyPhoto: hasAny, onPickSource: _pickPhoto,
      onRemove: () => setState(() { _pickedPhotoBytes = null; _photoChanged = true; _photoRemoved = true; }),
    );
  }

  Future<void> _updateProfile() async {
    if (_isUploading || _formKey.currentState?.validate() != true) return;
    String? finalPhotoUrl;
    if (_photoChanged && !_photoRemoved && _pickedPhotoBytes != null) {
      setState(() => _isUploading = true);
      try {
        finalPhotoUrl = await _uploader.uploadAvatar(_pickedPhotoBytes!);
      } catch (e) {
        if (mounted) { setState(() => _isUploading = false); ErrorHandler.showErrorSnackBar(context, e); }
        return;
      }
      if (!mounted) return;
      setState(() => _isUploading = false);
    }
    context.read<AuthBloc>().add(UpdateProfileEvent(
      name: _nameCtrl.text.trim(), phone: _phoneCtrl.text.trim(), city: _cityCtrl.text.trim(),
      photoUrl: _photoRemoved ? null : finalPhotoUrl, updatePhoto: _photoChanged,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('تعديل الملف الشخصي')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) {
          if (state is AuthProfileUpdated) {
            ErrorHandler.showSuccessSnackBar(ctx, 'تم تحديث البيانات بنجاح');
            ctx.pop();
          } else if (state is AuthAuthenticated && _nameCtrl.text.isEmpty) {
            setState(() => _fillFromState(state));
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
          }
        },
        builder: (_, state) {
          final isBusy = state is AuthLoading || _isUploading;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditProfileAvatarPicker(effectivePhoto: _photoRemoved ? null : _currentPhotoUrl, previewBytes: _pickedPhotoBytes, isLoading: isBusy, onTap: _showPhotoOptions),
                      const SizedBox(height: 14),
                      EditProfileFieldsCard(nameController: _nameCtrl, emailController: _emailCtrl, phoneController: _phoneCtrl, cityController: _cityCtrl),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: isBusy ? null : _updateProfile,
                          icon: isBusy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(LucideIcons.check, size: 18),
                          label: Text(_isUploading ? 'جاري رفع الصورة...' : (state is AuthLoading ? 'جاري الحفظ...' : 'حفظ التعديلات')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
