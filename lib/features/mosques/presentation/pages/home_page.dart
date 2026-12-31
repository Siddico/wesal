import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu_sheet.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/pages/saved_mosques_page.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_alerts_controller.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_app_bar.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_city_picker_sheet.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_data_controller.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_explore_tab.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_filters.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_floating_nav.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final _data = HomeDataController();
  final _mapCtrl = MapController();
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  final _savedKey = GlobalKey<SavedMosquesViewState>();
  late final HomeAlertsController _alerts;
  StreamSubscription<User?>? _authSub;

  int _activeTab = 0, _selectedSorting = 0, _pendingAdminCount = 0;
  bool _isMapView = false, _onlyAlwaysDua = false, _showMyMosques = false, _returnedFromSettings = false;
  String _searchQuery = '';
  String? _selectedCity, _lastAuthUid, _activeAnnouncementId;
  MosqueEntity? _selectedMapMosque;
  Map<String, dynamic>? _activeAnnouncement;

  User? get _currentUser => FirebaseAuth.instance.currentUser;
  bool _isAdmin(BuildContext ctx, User? u) {
    if (u == null) return false;
    if (u.uid == HomeAlertsController.superAdminUid) return true;
    final state = ctx.read<AuthBloc>().state;
    return state is AuthAuthenticated && state.user.role == UserRole.admin;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _data.addListener(_onDataChanged);
    _alerts = HomeAlertsController(
      onAnnouncement: (id, data, isNew) {
        if (!mounted || (data == null && _activeAnnouncement == null)) return;
        setState(() { _activeAnnouncementId = id; _activeAnnouncement = data; });
        if (isNew && data != null) {
          final t = data['title'] as String? ?? 'إشعار جديد', b = data['body'] as String? ?? '';
          ErrorHandler.showSuccessSnackBar(context, b.isNotEmpty ? '$t — $b' : t);
        }
      },
      onAdminCounts: (pending, reports, err, ok) {
        if (!mounted) return;
        if (pending + reports != _pendingAdminCount) setState(() => _pendingAdminCount = pending + reports);
        if (err != null) ErrorHandler.showErrorSnackBar(context, err);
        if (ok != null) ErrorHandler.showSuccessSnackBar(context, ok);
      },
    );
    _lastAuthUid = _currentUser?.uid;
    _authSub = FirebaseAuth.instance.authStateChanges().listen((u) {
      if (!mounted || u?.uid == _lastAuthUid) return;
      setState(() { _lastAuthUid = u?.uid; if (u == null) { _showMyMosques = false; _pendingAdminCount = 0; } });
      _alerts.syncNotificationTopics(u); _alerts.syncAdminAlertListeners(u); _alerts.startAppUpdateListener(() => context);
    });
    _scrollCtrl.addListener(() { if (_scrollCtrl.hasClients && _scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 260) _data.loadNextPage(); });
    _data.init(); _alerts.startAnnouncementListener(); _alerts.syncAdminAlertListeners(_currentUser); _alerts.startAppUpdateListener(() => context);
    Future.delayed(const Duration(milliseconds: 900), () { if (mounted) _alerts.syncNotificationTopics(_currentUser); });
  }

  void _onDataChanged() { if (mounted) setState(() {}); }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel(); _alerts.dispose(); _data.removeListener(_onDataChanged); _data.dispose();
    _searchCtrl.dispose(); _scrollCtrl.dispose(); _mapCtrl.dispose();
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && (_returnedFromSettings || !_data.hasUserLocation)) { _returnedFromSettings = false; _data.getUserLocation(silent: true); }
  }
  Future<void> _handleLocationAction() => _data.locationHelper.handleBannerAction(context, _data.locationStatus, onMarkSettingsReturn: () => _returnedFromSettings = true, onRetry: () => _data.getUserLocation(silent: false));
  Future<void> _onRecenter() async {
    final r = await _data.getUserLocation(silent: false);
    if (!mounted) return;
    if (r.isSuccess && r.position != null) { _mapCtrl.move(LatLng(r.position!.latitude, r.position!.longitude), 14); }
    else if (r.status == LocationStatus.serviceDisabled || r.status == LocationStatus.permissionDeniedForever) { await _handleLocationAction(); }
    else if (r.userMessage.isNotEmpty) { ErrorHandler.showErrorSnackBar(context, r.userMessage); }
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;
    final cities = extractAvailableCities(_data.loadedMosques);
    final mosques = filterAndSortMosques(
      source: _data.loadedMosques, selectedCity: _selectedCity, searchQuery: _searchQuery, onlyAlwaysDua: _onlyAlwaysDua,
      showMyMosques: _showMyMosques, currentUid: user?.uid, selectedSorting: _selectedSorting,
      hasUserLocation: _data.hasUserLocation, latitude: _data.latitude, longitude: _data.longitude, roadEstimates: _data.roadEstimates,
    );
    final navClearance = MediaQuery.paddingOf(context).bottom + 96;
    return Scaffold(
      extendBody: true,
      appBar: HomeAppBar(
        activeTab: _activeTab, hasAnnouncement: _activeAnnouncement != null, isAdmin: _isAdmin(context, user), pendingAdminCount: _pendingAdminCount,
        onAdminTap: () async { await context.push(AppRoutes.adminPanel); if (!mounted) return; _alerts.syncAdminAlertListeners(_currentUser); _data.loadFirstPage(); },
      ),
      body: IndexedStack(index: _activeTab, children: [
        HomeExploreTab(
          data: _data, mapController: _mapCtrl, scrollController: _scrollCtrl, searchController: _searchCtrl, searchQuery: _searchQuery,
          onSearchChanged: (v) => setState(() => _searchQuery = v), onClearSearch: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); },
          isMapView: _isMapView, onMapViewChanged: (v) => setState(() => _isMapView = v), cities: cities, selectedCity: _selectedCity,
          onSelectCity: (c) => setState(() => _selectedCity = c), selectedSorting: _selectedSorting, onSortingChanged: (v) => setState(() => _selectedSorting = v),
          onlyAlwaysDua: _onlyAlwaysDua, onToggleAlwaysDua: () => setState(() => _onlyAlwaysDua = !_onlyAlwaysDua), currentUid: user?.uid,
          showMyMosques: _showMyMosques, onToggleMyMosques: () => setState(() => _showMyMosques = !_showMyMosques), mosques: mosques,
          selectedMapMosque: _selectedMapMosque, onSelectMapMosque: (m) => setState(() => _selectedMapMosque = m), navClearance: navClearance, onRecenter: _onRecenter,
          onRefresh: () async { await _data.getUserLocation(); await _data.loadFirstPage(); }, activeAnnouncement: _activeAnnouncement,
          onDismissAnnouncement: () async { await _alerts.dismissAnnouncement(_activeAnnouncementId); if (mounted) setState(() { _activeAnnouncement = null; _activeAnnouncementId = null; }); },
          onLocationAction: _handleLocationAction,
          onClearFilters: () { _searchCtrl.clear(); setState(() { _searchQuery = ''; _selectedCity = null; _onlyAlwaysDua = false; _showMyMosques = false; }); },
        ),
        SavedMosquesView(key: _savedKey, bottomPadding: navClearance, onExplorePressed: () => setState(() => _activeTab = 0)),
      ]),
      bottomNavigationBar: HomeFloatingNav(
        activeTab: _activeTab, isSignedIn: user != null,
        onExploreTap: () => setState(() { if (_activeTab == 0 && _isMapView) { _isMapView = false; } else if (_activeTab != 0) { _activeTab = 0; } }),
        onFavoritesTap: () { setState(() => _activeTab = 1); _savedKey.currentState?.reload(); },
        onAccountTap: () => showAccountMenuSheet(context),
        onAddTap: () async { if (_currentUser == null) { showHomeLoginPromptDialog(context, AppRoutes.addMosque); return; } if (await context.push<bool>(AppRoutes.addMosque) == true && mounted) _data.loadFirstPage(); },
      ),
    );
  }
}
