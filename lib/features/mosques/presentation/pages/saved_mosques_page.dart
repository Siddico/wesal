import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/mosque_card_skeleton.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/widgets/saved/saved_mosques_list.dart';

/// Standalone route wrapper for `/saved-mosques`.
class SavedMosquesPage extends StatelessWidget {
  const SavedMosquesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('المساجد المحفوظة')),
      body: const SavedMosquesView(),
    );
  }
}

/// Embeddable Favorites view (used inside `HomePage` and `SavedMosquesPage`).
class SavedMosquesView extends StatefulWidget {
  final double bottomPadding;
  final VoidCallback? onExplorePressed;
  const SavedMosquesView({super.key, this.bottomPadding = 24, this.onExplorePressed});
  @override
  State<SavedMosquesView> createState() => SavedMosquesViewState();
}

class SavedMosquesViewState extends State<SavedMosquesView> {
  final _repo = getIt<MosqueRepository>();
  final _localFavs = getIt<LocalFavoritesDataSource>();
  StreamSubscription<User?>? _authSub;
  Stream<List<MosqueEntity>>? _cloudStream;
  List<MosqueEntity>? _guestMosques;
  bool _loadingGuest = false;
  String? _activeUid;

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _syncForUser(_currentUser);
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted && user?.uid != _activeUid) _syncForUser(user);
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> reload() => _syncForUser(_currentUser, forceGuestReload: true);

  Future<void> _syncForUser(User? user, {bool forceGuestReload = false}) async {
    _activeUid = user?.uid;
    if (user != null) {
      final localIds = _localFavs.getSavedIds();
      if (localIds.isNotEmpty) {
        final merged = await _repo.mergeLocalFavorites(user.uid, localIds);
        merged.fold((_) {}, (_) => _localFavs.clear());
      }
      if (!mounted || _currentUser?.uid != user.uid) return;
      setState(() {
        _guestMosques = null;
        _cloudStream = _repo.getSavedMosquesStream(user.uid);
      });
    } else {
      if (_cloudStream != null) setState(() => _cloudStream = null);
      if (forceGuestReload || _guestMosques == null) await _loadGuestFavorites();
    }
  }

  Future<void> _loadGuestFavorites() async {
    if (!mounted) return;
    setState(() => _loadingGuest = true);
    final ids = _localFavs.getSavedIds();
    if (ids.isEmpty) {
      if (mounted) setState(() { _guestMosques = const []; _loadingGuest = false; });
      return;
    }
    final res = await _repo.getMosquesByIds(ids);
    if (!mounted) return;
    setState(() { _guestMosques = res.fold((_) => const [], (l) => l); _loadingGuest = false; });
  }

  Widget _skeleton() => ListView.builder(
        padding: EdgeInsets.only(top: 6, bottom: widget.bottomPadding),
        itemCount: 4,
        itemBuilder: (_, _) => const MosqueCardSkeleton(),
      );

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;
    if (user == null || _activeUid != user.uid) {
      if (_loadingGuest || _guestMosques == null) return _skeleton();
      return SavedMosquesList(
        mosques: _guestMosques!, isGuest: true, bottomPadding: widget.bottomPadding,
        onExplorePressed: widget.onExplorePressed, onRefresh: reload,
        onAfterGuestDetails: () async { if (mounted) await _loadGuestFavorites(); },
        onRemove: (id) async { await _localFavs.toggleSaved(id); await _loadGuestFavorites(); },
      );
    }
    if (_cloudStream == null) return _skeleton();
    return StreamBuilder<List<MosqueEntity>>(
      stream: _cloudStream,
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) return _skeleton();
        if (snap.hasError) return const EmptyStateView(icon: LucideIcons.circleAlert, title: 'تعذر تحميل المفضلة');
        return SavedMosquesList(
          mosques: snap.data ?? const [], isGuest: false, bottomPadding: widget.bottomPadding,
          onExplorePressed: widget.onExplorePressed, onRefresh: reload,
          onAfterGuestDetails: () async {},
          onRemove: (id) => _repo.toggleSavedMosque(user.uid, id),
        );
      },
    );
  }
}
