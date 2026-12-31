import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/theme_mode_selector.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_shared.dart';
import 'package:wassal/features/auth/presentation/widgets/profile/profile_hero_card.dart';
import 'package:wassal/features/auth/presentation/widgets/profile/profile_menu_tiles.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() => context.read<AuthBloc>().add(const GetCurrentUserEvent());

  Future<void> _onDelete() async {
    final ok = await confirmAccountDialog(context, title: 'حذف الحساب', content: 'هل أنت متأكد؟ لا يمكن التراجع عن ذلك.', confirmLabel: 'حذف');
    if (ok && mounted) context.read<AuthBloc>().add(const DeleteAccountEvent());
  }

  Future<void> _onLogout() async {
    final ok = await confirmAccountDialog(context, title: 'تسجيل الخروج', content: 'هل أنت متأكد من تسجيل الخروج؟', confirmLabel: 'تسجيل الخروج');
    if (!ok || !mounted) return;
    setState(() => _isLoggingOut = true);
    context.read<AuthBloc>().add(const LogoutEvent());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: const WassalBackButton(),
        leadingWidth: 56,
        title: const Text('حسابي'),
        actions: [
          IconButton(
            tooltip: 'تحديث البيانات',
            onPressed: () async {
              await getIt<AuthLocalDataSource>().clearCache();
              if (!context.mounted) return;
              _refresh();
              ErrorHandler.showSuccessSnackBar(context, 'جاري تحديث البيانات...');
            },
            icon: const Icon(LucideIcons.refreshCw, size: 19),
          ),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) async {
          if (state is AuthAccountDeleted) {
            await getIt<LocalFavoritesDataSource>().clear();
            if (!ctx.mounted) return;
            ErrorHandler.showSuccessSnackBar(ctx, 'تم حذف الحساب بنجاح');
            ctx.go(AppRoutes.home);
          } else if (state is AuthUnauthenticated) {
            if (_isLoggingOut) { ErrorHandler.showSuccessSnackBar(ctx, 'تم تسجيل الخروج بنجاح'); _isLoggingOut = false; }
            ctx.go(AppRoutes.home);
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
            if (_isLoggingOut) { _isLoggingOut = false; _refresh(); }
          }
        },
        builder: (_, state) {
          if (state is AuthAuthenticated) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(children: [
                    ProfileHeroCard(user: state.user),
                    const SizedBox(height: 18),
                    const ThemeModeSelector(),
                    const SizedBox(height: 16),
                    ProfileMenuList(user: state.user, onLogout: _onLogout, onDelete: _onDelete),
                  ]),
                ),
              ),
            );
          }
          if (state is AuthError) {
            return EmptyStateView(icon: LucideIcons.alertCircle, title: 'تعذر تحميل بيانات الحساب', subtitle: state.message, accent: palette.danger, actionLabel: 'إعادة المحاولة', onAction: _refresh);
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
