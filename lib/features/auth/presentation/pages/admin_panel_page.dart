import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_app_update_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_broadcast_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_hero_stats.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_mosques_list.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_reports_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_search_and_tabs.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_users_sheet.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;

  late Future<AdminStats> _statsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _statsFuture = loadAdminStats(_firestore);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _refreshStats() {
    setState(() {
      _statsFuture = loadAdminStats(_firestore);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: const WassalBackButton(),
        leadingWidth: 56,
        title: const Text('لوحة الإدارة'),
        actions: [
          IconButton(
            tooltip: 'إدارة تحديث التطبيق',
            onPressed: () =>
                showAdminAppUpdateSheet(context, firestore: _firestore),
            icon: Icon(LucideIcons.arrowUpCircle, size: 19, color: palette.gold),
          ),
          IconButton(
            tooltip: 'إشعار عام للجميع',
            onPressed: () =>
                showAdminBroadcastSheet(context, firestore: _firestore),
            icon: Icon(LucideIcons.megaphone, size: 19, color: palette.gold),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              tooltip: 'تحديث',
              onPressed: _refreshStats,
              icon: const Icon(LucideIcons.refreshCw, size: 19),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              AdminHeroStats(
                statsFuture: _statsFuture,
                onSelectTab: _tabController.animateTo,
                onOpenReports: () => showAdminReportsSheet(
                  context,
                  firestore: _firestore,
                  onChanged: _refreshStats,
                ),
                onOpenUsers: () => showAdminUsersSheet(
                  context,
                  firestore: _firestore,
                ),
              ),
              AdminSearchAndTabs(
                searchController: _searchController,
                searchQuery: _searchQuery,
                onSearchChanged: (v) => setState(() => _searchQuery = v),
                onClearSearch: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                tabController: _tabController,
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    for (final status in const [
                      'pending',
                      'approved',
                      'hidden',
                      'rejected',
                      'all',
                    ])
                      AdminMosquesList(
                        firestore: _firestore,
                        filterStatus: status,
                        searchQuery: _searchQuery,
                        onChanged: _refreshStats,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
