import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_app_update_fields.dart';

Future<void> showAdminAppUpdateSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
}) =>
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AdminAppUpdateSheetBody(parentContext: context, firestore: firestore),
    );

class _AdminAppUpdateSheetBody extends StatefulWidget {
  final BuildContext parentContext;
  final FirebaseFirestore firestore;
  const _AdminAppUpdateSheetBody({required this.parentContext, required this.firestore});

  @override
  State<_AdminAppUpdateSheetBody> createState() => _AdminAppUpdateSheetBodyState();
}

class _AdminAppUpdateSheetBodyState extends State<_AdminAppUpdateSheetBody> {
  final _versionCtrl = TextEditingController();
  final _buildCtrl = TextEditingController();
  final _androidUrlCtrl = TextEditingController(text: AppReleaseConfig.defaultDownloadUrl);
  final _iosUrlCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _enabled = true, _forceUpdate = false, _loading = true, _saving = false, _popped = false;
  AppUpdateInfo? _existing;

  DocumentReference<Map<String, dynamic>> get _docRef =>
      widget.firestore.collection(AppReleaseConfig.collection).doc(AppReleaseConfig.documentId);

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  @override
  void dispose() {
    _versionCtrl.dispose(); _buildCtrl.dispose();
    _androidUrlCtrl.dispose(); _iosUrlCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrent() async {
    try {
      final snap = await _docRef.get();
      if (!mounted) return;
      if (snap.exists && snap.data() != null) {
        final info = AppUpdateInfo.fromMap(snap.data()!);
        _existing = info;
        _versionCtrl.text = info.latestVersion;
        _buildCtrl.text = '${info.latestBuild}';
        _androidUrlCtrl.text = info.androidUrl;
        _iosUrlCtrl.text = info.iosUrl;
        _notesCtrl.text = info.notes;
        _enabled = info.enabled;
        _forceUpdate = info.forceUpdate;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final version = _versionCtrl.text.trim();
    final buildNum = int.tryParse(_buildCtrl.text.trim());
    final err = AppReleaseConfig.validateUpdateInput(
      enabled: _enabled, version: version, buildNum: buildNum,
      rawAndroidUrl: _androidUrlCtrl.text, rawIosUrl: _iosUrlCtrl.text,
    );
    if (err != null) { ErrorHandler.showErrorSnackBar(context, err); return; }
    final finalVersion = version.isEmpty ? AppReleaseConfig.currentVersionName : version;
    final finalBuild = buildNum ?? AppReleaseConfig.currentBuildNumber;
    final safeAndroid = AppReleaseConfig.safeHttpsUrl(_androidUrlCtrl.text) ??
        AppReleaseConfig.defaultDownloadUrl;
    final safeIos = AppReleaseConfig.safeHttpsUrl(_iosUrlCtrl.text) ?? '';
    setState(() => _saving = true);
    try {
      final info = AppUpdateInfo(
        enabled: _enabled, latestVersion: finalVersion, latestBuild: finalBuild,
        notes: _notesCtrl.text.trim(), downloadUrl: safeAndroid,
        androidUrl: safeAndroid, iosUrl: safeIos, forceUpdate: _forceUpdate,
      );
      await _docRef.set(info.toFirestoreMap());
      if (_popped) return;
      _popped = true;
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.parentContext.mounted) {
          ErrorHandler.showSuccessSnackBar(
            widget.parentContext,
            _enabled ? 'تم نشر التحديث ($finalVersion+$finalBuild) للمستخدمين' : 'تم إيقاف رسالة التحديث',
          );
        }
      });
    } catch (e) {
      if (mounted) { setState(() => _saving = false); ErrorHandler.showErrorSnackBar(context, e); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: _loading
          ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          : Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminAppUpdateFields(
                  existing: _existing, enabled: _enabled, forceUpdate: _forceUpdate,
                  onEnabledChanged: (v) => setState(() => _enabled = v),
                  onForceChanged: (v) => setState(() => _forceUpdate = v),
                  versionCtrl: _versionCtrl, buildCtrl: _buildCtrl,
                  androidUrlCtrl: _androidUrlCtrl, iosUrlCtrl: _iosUrlCtrl, notesCtrl: _notesCtrl,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Icon(_enabled ? LucideIcons.send : LucideIcons.ban, size: 17),
                    label: Text(_saving ? 'جاري الحفظ...' : (_enabled ? 'حفظ ونشر فوراً' : 'إيقاف وإلغاء التحديث')),
                  ),
                ),
              ],
            ),
    );
  }
}
