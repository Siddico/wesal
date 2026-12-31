import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/core/widgets/mosque_card_skeleton.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/widgets/my_mosques/my_mosque_list_item.dart';
import 'package:wassal/features/mosques/presentation/widgets/my_mosques/my_mosques_summary_card.dart';

class MyMosquesPage extends StatefulWidget {
  const MyMosquesPage({super.key});
  @override
  State<MyMosquesPage> createState() => _MyMosquesPageState();
}

class _MyMosquesPageState extends State<MyMosquesPage> {
  final _repo = getIt<MosqueRepository>();
  Stream<List<MosqueEntity>>? _stream;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) _stream = _repo.getUserMosquesStream(user.uid);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _stream == null) {
      return Scaffold(
        appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('مساجدي')),
        body: EmptyStateView(
          icon: LucideIcons.lockKeyhole,
          title: 'سجّل دخولك أولاً',
          subtitle: 'لمتابعة حالة المساجد التي أضفتها',
          actionLabel: 'تسجيل الدخول',
          onAction: () => context.push(AppRoutes.login),
        ),
      );
    }

    return StreamBuilder<List<MosqueEntity>>(
      stream: _stream,
      builder: (ctx, snap) {
        final mosques = snap.data ?? const <MosqueEntity>[];
        final isEmpty = snap.hasData && mosques.isEmpty;
        return Scaffold(
          appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('مساجدي')),
          floatingActionButton: isEmpty || snap.hasError
              ? null
              : Tooltip(
                  message: 'إضافة مسجد',
                  child: GestureDetector(
                    onTap: () => ctx.push(AppRoutes.addMosque),
                    child: GlassIconBadge(
                      icon: LucideIcons.plus,
                      color: ctx.isDark ? palette.gold : const Color(0xFF0E1D30),
                      iconColor: ctx.isDark ? const Color(0xFF08111D) : palette.goldLight,
                      size: 58, iconSize: 24, radius: 29, filled: true,
                    ),
                  ),
                ),
          body: _buildBody(ctx, snap, mosques, palette),
        );
      },
    );
  }

  Widget _buildBody(BuildContext ctx, AsyncSnapshot<List<MosqueEntity>> snap, List<MosqueEntity> mosques, WassalPalette palette) {
    if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
      return ListView.builder(padding: const EdgeInsets.only(top: 10), itemCount: 4, itemBuilder: (_, _) => const MosqueCardSkeleton());
    }
    if (snap.hasError) {
      return EmptyStateView(icon: LucideIcons.circleAlert, title: 'تعذر تحميل مساجدك', subtitle: ErrorHandler.getErrorMessage(snap.error), accent: palette.danger);
    }
    if (mosques.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.landmark, title: 'لم تضف أي مسجد بعد', subtitle: 'شارك مسجدك القريب ليستفيد الجميع',
        actionLabel: 'إضافة مسجد', onAction: () => ctx.push(AppRoutes.addMosque),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(children: [
          MyMosquesSummaryCard(mosques: mosques),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 96),
              itemCount: mosques.length,
              itemBuilder: (_, i) => MyMosqueListItem(mosque: mosques[i]),
            ),
          ),
        ]),
      ),
    );
  }
}
