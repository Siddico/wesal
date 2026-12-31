import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_guest_view.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_member_view.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_shared.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';

/// Unified sleek bottom sheet for both Guests («المزيد») and Members («حسابي»).
Future<void> showAccountMenuSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AccountMenuSheetBody(parentContext: context),
  );
}

class _AccountMenuSheetBody extends StatefulWidget {
  final BuildContext parentContext;
  const _AccountMenuSheetBody({required this.parentContext});
  @override
  State<_AccountMenuSheetBody> createState() => _AccountMenuSheetBodyState();
}

class _AccountMenuSheetBodyState extends State<_AccountMenuSheetBody> {
  bool _isLoggingOut = false;
  bool _isDeleting = false;
  bool _hasPopped = false;
  User? _initialUser;

  @override
  void initState() {
    super.initState();
    _initialUser = FirebaseAuth.instance.currentUser;
    if (_initialUser != null) {
      final bloc = context.read<AuthBloc>();
      if (bloc.state is! AuthAuthenticated) {
        bloc.add(const GetCurrentUserEvent());
      }
    }
  }

  void _safePopAndToast(String message) {
    if (_hasPopped) return;
    _hasPopped = true;
    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.parentContext.mounted) {
        ErrorHandler.showSuccessSnackBar(widget.parentContext, message);
      }
    });
  }

  Future<void> _confirmLogout() async {
    final ok = await confirmAccountDialog(
      context,
      title: 'تسجيل الخروج',
      content: 'هل أنت متأكد من تسجيل الخروج؟',
      confirmLabel: 'خروج',
    );
    if (!ok || !mounted) return;
    setState(() => _isLoggingOut = true);
    context.read<AuthBloc>().add(const LogoutEvent());
  }

  Future<void> _confirmDelete() async {
    final ok = await confirmAccountDialog(
      context,
      title: 'حذف الحساب',
      content: 'هل أنت متأكد؟ لا يمكن التراجع عن ذلك.',
      confirmLabel: 'حذف',
    );
    if (!ok || !mounted) return;
    setState(() => _isDeleting = true);
    context.read<AuthBloc>().add(const DeleteAccountEvent());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final firebaseUser = _initialUser ?? FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
            ),
          ),
          if (firebaseUser == null)
            AccountMenuGuestView(parentContext: widget.parentContext)
          else
            BlocConsumer<AuthBloc, AuthState>(
              listener: (ctx, state) async {
                if (state is AuthAccountDeleted) {
                  await getIt<LocalFavoritesDataSource>().clear();
                  _isDeleting = false;
                  _safePopAndToast('تم حذف الحساب بنجاح');
                } else if (state is AuthUnauthenticated) {
                  if (_isLoggingOut) {
                    _isLoggingOut = false;
                    _safePopAndToast('تم تسجيل الخروج بنجاح');
                  } else if (_isDeleting) {
                    _isDeleting = false;
                    _safePopAndToast('تم حذف الحساب بنجاح');
                  }
                } else if (state is AuthError) {
                  _isLoggingOut = false;
                  _isDeleting = false;
                  if (mounted) ErrorHandler.showErrorSnackBar(ctx, state.message);
                }
              },
              builder: (_, state) => AccountMenuMemberView(
                parentContext: widget.parentContext,
                firebaseUser: firebaseUser,
                user: state is AuthAuthenticated ? state.user : null,
                isBusy: state is AuthLoading || _isLoggingOut || _isDeleting,
                isLoggingOut: _isLoggingOut,
                isDeleting: _isDeleting,
                onLogout: _confirmLogout,
                onDeleteAccount: _confirmDelete,
              ),
            ),
        ],
      ),
    );
  }
}
