import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_user_tile.dart';

Future<void> showAdminUsersSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
}) =>
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AdminUsersSheetBody(firestore: firestore),
    );

class _AdminUsersSheetBody extends StatefulWidget {
  final FirebaseFirestore firestore;
  const _AdminUsersSheetBody({required this.firestore});
  @override
  State<_AdminUsersSheetBody> createState() => _AdminUsersSheetBodyState();
}

class _AdminUsersSheetBodyState extends State<_AdminUsersSheetBody> {
  static const int _pageSize = 20;
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool _loading = true, _loadingMore = false, _hasMore = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadPage(reset: true);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose(); _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.hasClients && _scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 220) {
      _loadPage();
    }
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (reset) { setState(() { _loading = true; _error = null; _docs.clear(); _lastDoc = null; _hasMore = true; }); }
    else if (_loadingMore || !_hasMore || _lastDoc == null) { return; }
    else { setState(() => _loadingMore = true); }
    try {
      var q = widget.firestore.collection('users').orderBy(FieldPath.documentId).limit(_pageSize);
      if (!reset && _lastDoc != null) q = q.startAfterDocument(_lastDoc!);
      final snap = await q.get();
      if (!mounted) return;
      setState(() {
        _docs.addAll(snap.docs);
        _lastDoc = snap.docs.isNotEmpty ? snap.docs.last : _lastDoc;
        _hasMore = snap.docs.length >= _pageSize;
        _loading = false; _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _loadingMore = false; if (reset) _error = ErrorHandler.getErrorMessage(e); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _docs
        : _docs.where((d) {
            final m = d.data();
            return (m['name'] as String? ?? '').toLowerCase().contains(q) ||
                (m['email'] as String? ?? '').toLowerCase().contains(q) ||
                (m['city'] as String? ?? '').toLowerCase().contains(q);
          }).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.84,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Column(children: [
              Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10))),
              Row(children: [
                GlassIconBadge(icon: LucideIcons.users, color: palette.gold, size: 38, iconSize: 18, radius: 12),
                const SizedBox(width: 12),
                Expanded(child: Text('الأعضاء المسجلون (${_docs.length}${_hasMore ? '+' : ''})', style: Theme.of(context).textTheme.titleLarge)),
                IconButton(tooltip: 'تحديث', onPressed: () => _loadPage(reset: true), icon: const Icon(LucideIcons.refreshCw, size: 18)),
              ]),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true, prefixIcon: const Icon(LucideIcons.search, size: 17),
                  hintText: 'ابحث بالاسم أو البريد أو المدينة...',
                  suffixIcon: _query.isEmpty ? null : IconButton(icon: const Icon(LucideIcons.x, size: 16), onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); }),
                ),
              ),
            ]),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? EmptyStateView(icon: LucideIcons.circleAlert, title: 'تعذر تحميل الأعضاء', subtitle: _error, accent: palette.danger, actionLabel: 'إعادة المحاولة', onAction: () => _loadPage(reset: true))
                    : filtered.isEmpty
                        ? EmptyStateView(icon: LucideIcons.users, title: q.isEmpty ? 'لا يوجد أعضاء بعد' : 'لا توجد نتائج مطابقة', subtitle: q.isEmpty ? null : 'حمّل المزيد أو جرّب كلمة بحث أخرى')
                        : ListView.builder(
                            controller: _scrollCtrl,
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length + (_hasMore ? 1 : 0),
                            itemBuilder: (_, i) {
                              if (i >= filtered.length) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Center(
                                    child: _loadingMore
                                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                                        : TextButton.icon(onPressed: _loadPage, icon: const Icon(LucideIcons.chevronDown, size: 16), label: const Text('تحميل المزيد')),
                                  ),
                                );
                              }
                              final d = filtered[i];
                              return AdminUserTile(userId: d.id, data: d.data());
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
