import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

Future<void> showAdminAppUpdateSheet(BuildContext context, {required FirebaseFirestore firestore}) =>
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
  final _urlCtrl = TextEditingController(text: AppReleaseConfig.defaultDownloadUrl);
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
    _versionCtrl.dispose(); _buildCtrl.dispose(); _urlCtrl.dispose(); _notesCtrl.dispose();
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
        _urlCtrl.text = info.downloadUrl;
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
      enabled: _enabled, version: version, buildNum: buildNum, rawUrl: _urlCtrl.text,
    );
    if (err != null) { ErrorHandler.showErrorSnackBar(context, err); return; }
    final finalVersion = version.isEmpty ? AppReleaseConfig.currentVersionName : version;
    final finalBuild = buildNum ?? AppReleaseConfig.currentBuildNumber;
    final safeUrl = AppReleaseConfig.safeHttpsUrl(_urlCtrl.text)!;
    setState(() => _saving = true);
    try {
      final info = AppUpdateInfo(
        enabled: _enabled, latestVersion: finalVersion, latestBuild: finalBuild,
        notes: _notesCtrl.text.trim(), downloadUrl: safeUrl, forceUpdate: _forceUpdate,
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
    final palette = context.palette;
    final badgeText = _existing != null
        ? 'الحالي: ${AppReleaseConfig.currentVersionName}+${AppReleaseConfig.currentBuildNumber} • المنشور: ${_existing!.latestVersion}+${_existing!.latestBuild}'
        : 'الإصدار الحالي: ${AppReleaseConfig.currentVersionName} (Build ${AppReleaseConfig.currentBuildNumber})';
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: _loading
          ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          : Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)))),
                Row(children: [
                  GlassIconBadge(icon: LucideIcons.arrowUpCircle, color: palette.gold, size: 38, iconSize: 18, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(child: Text('إدارة تحديث التطبيق', style: Theme.of(context).textTheme.titleLarge)),
                ]),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(12)),
                  child: Text(badgeText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تفعيل رسالة التحديث للمستخدمين'), value: _enabled, onChanged: (v) => setState(() => _enabled = v)),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تحديث إجباري (إخفاء زر لاحقاً)'), value: _forceUpdate, onChanged: (v) => setState(() => _forceUpdate = v)),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: TextField(controller: _versionCtrl, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'الإصدار الجديد', hintText: '1.0.1'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _buildCtrl, keyboardType: TextInputType.number, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'Build الجديد', hintText: '2'))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: _urlCtrl, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'رابط التحميل (https)')),
                const SizedBox(height: 10),
                TextField(controller: _notesCtrl, maxLines: 3, maxLength: 350, decoration: const InputDecoration(labelText: 'ما الجديد في التحديث؟', hintText: 'اكتب أبرز المزايا والتحسينات...')),
                const SizedBox(height: 10),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(_enabled ? LucideIcons.send : LucideIcons.ban, size: 17),
                    label: Text(_saving ? 'جاري الحفظ...' : (_enabled ? 'حفظ ونشر فوراً' : 'إيقاف وإلغاء التحديث')),
                  ),
                ),
              ],
            ),
    );
  }
}
