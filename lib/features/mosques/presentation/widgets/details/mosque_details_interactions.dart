import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

void showMosqueLoginDialog(BuildContext context, String mosqueId) {
  showDialog(
    context: context,
    builder: (dc) => AlertDialog(
      title: const Text('سجّل دخولك أولاً'),
      content: const Text('للمتابعة ومشاركة تقييمك مع الآخرين.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dc), child: const Text('لاحقاً')),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(dc);
            context.push('${AppRoutes.login}?from=${Uri.encodeComponent('/mosque/$mosqueId')}');
          },
          child: const Text('تسجيل الدخول'),
        ),
      ],
    ),
  );
}

Future<({double? rating, bool verified, bool saved})> loadMosqueUserState({
  required BuildContext context,
  required MosqueRepository repo,
  required LocalFavoritesDataSource localFavs,
  required String mosqueId,
}) async {
  final auth = context.read<AuthBloc>().state;
  if (auth is! AuthAuthenticated) {
    return (rating: null, verified: false, saved: localFavs.isSaved(mosqueId));
  }
  final results = await Future.wait([
    repo.getUserRating(mosqueId, auth.user.id),
    repo.hasUserVerified(mosqueId, auth.user.id),
    repo.isMosqueSaved(auth.user.id, mosqueId),
  ]);
  return (
    rating: (results[0] as dynamic).fold((_) => null, (r) => r) as double?,
    verified: (results[1] as dynamic).fold((_) => false, (v) => v) as bool,
    saved: (results[2] as dynamic).fold((_) => false, (s) => s) as bool,
  );
}

Future<bool?> toggleMosqueFavorite({
  required BuildContext context,
  required MosqueRepository repo,
  required LocalFavoritesDataSource localFavs,
  required String mosqueId,
}) async {
  final auth = context.read<AuthBloc>().state;
  if (auth is! AuthAuthenticated) {
    final now = await localFavs.toggleSaved(mosqueId);
    if (context.mounted) {
      ErrorHandler.showSuccessSnackBar(context, now ? 'تم الحفظ في المفضلة' : 'تمت الإزالة من المفضلة');
    }
    return now;
  }
  final res = await repo.toggleSavedMosque(auth.user.id, mosqueId);
  return res.fold(
    (f) {
      if (context.mounted) ErrorHandler.showErrorSnackBar(context, f.message);
      return null;
    },
    (now) {
      if (context.mounted) {
        ErrorHandler.showSuccessSnackBar(context, now ? 'تم الحفظ في المفضلة' : 'تمت الإزالة من المفضلة');
      }
      return now;
    },
  );
}
