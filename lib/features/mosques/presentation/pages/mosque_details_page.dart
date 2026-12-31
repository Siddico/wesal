import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/mosque_details_skeleton.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_details_bloc.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_header.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_info_section.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_interactions.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_map_section.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_meta_blocks.dart';
import 'package:wassal/features/mosques/presentation/widgets/details/mosque_details_rating_card.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_live_section.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_story_share_sheet.dart';
import 'package:wassal/features/mosques/presentation/widgets/report_mosque_sheet.dart';

class MosqueDetailsPage extends StatefulWidget {
  final String mosqueId;
  const MosqueDetailsPage({super.key, required this.mosqueId});
  @override
  State<MosqueDetailsPage> createState() => _MosqueDetailsPageState();
}

class _MosqueDetailsPageState extends State<MosqueDetailsPage> {
  final _repo = getIt<MosqueRepository>();
  final _localFavs = getIt<LocalFavoritesDataSource>();
  double _userRating = 0;
  double? _existingRating;
  bool _isCheckingRating = true, _hasVerified = false, _isVerifying = false, _isSaved = false, _isTogglingSave = false;

  @override
  void initState() {
    super.initState();
    context.read<MosqueDetailsBloc>().add(GetMosqueDetailsEvent(widget.mosqueId));
    _loadInteractions();
  }

  Future<void> _loadInteractions() async {
    final s = await loadMosqueUserState(context: context, repo: _repo, localFavs: _localFavs, mosqueId: widget.mosqueId);
    if (!mounted) return;
    setState(() {
      _existingRating = s.rating;
      if (s.rating != null) _userRating = s.rating!;
      _hasVerified = s.verified; _isSaved = s.saved; _isCheckingRating = false;
    });
  }

  Future<void> _verifyMosque() async {
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) { showMosqueLoginDialog(context, widget.mosqueId); return; }
    if (_hasVerified || _isVerifying) return;
    setState(() => _isVerifying = true);
    final res = await _repo.verifyMosque(widget.mosqueId, auth.user.id);
    if (!mounted) return;
    setState(() => _isVerifying = false);
    res.fold((f) => ErrorHandler.showErrorSnackBar(context, f.message), (_) {
      setState(() => _hasVerified = true);
      ErrorHandler.showSuccessSnackBar(context, 'جزاك الله خيراً! تم تأكيد معلومات المسجد');
      context.read<MosqueDetailsBloc>().add(GetMosqueDetailsEvent(widget.mosqueId));
    });
  }

  Future<void> _toggleSave() async {
    if (_isTogglingSave) return;
    setState(() => _isTogglingSave = true);
    final now = await toggleMosqueFavorite(context: context, repo: _repo, localFavs: _localFavs, mosqueId: widget.mosqueId);
    if (!mounted) return;
    setState(() { if (now != null) _isSaved = now; _isTogglingSave = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<MosqueDetailsBloc, MosqueDetailsState>(
        listener: (ctx, state) {
          if (state is MosqueRatingSubmitted) {
            ErrorHandler.showSuccessSnackBar(ctx, 'شكراً على تقييمك!');
            ctx.read<MosqueDetailsBloc>().add(GetMosqueDetailsEvent(widget.mosqueId));
            _loadInteractions();
          } else if (state is MosqueDetailsError) { ErrorHandler.showErrorSnackBar(ctx, state.message); }
        },
        child: BlocBuilder<MosqueDetailsBloc, MosqueDetailsState>(
          builder: (ctx, state) {
            if (state is MosqueDetailsLoading) return const MosqueDetailsSkeleton();
            if (state is MosqueDetailsError) {
              return Scaffold(
                appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text(AppStrings.mosqueDetails)),
                body: EmptyStateView(
                  icon: LucideIcons.alertCircle, title: 'تعذر تحميل بيانات المسجد', subtitle: state.message,
                  accent: ctx.palette.danger, actionLabel: AppStrings.retry,
                  onAction: () => ctx.read<MosqueDetailsBloc>().add(GetMosqueDetailsEvent(widget.mosqueId)),
                ),
              );
            }
            if (state is MosqueDetailsLoaded) return _buildContent(state.mosque);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildContent(MosqueEntity mosque) {
    final auth = context.read<AuthBloc>().state;
    return CustomScrollView(slivers: [
      MosqueDetailsSliverHeader(isSaved: _isSaved, isTogglingSave: _isTogglingSave, onToggleSave: _toggleSave, onShare: () => showMosqueShareSheet(context, mosque)),
      SliverToBoxAdapter(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                MosqueDetailsInfoSection(mosque: mosque, hasVerified: _hasVerified, isVerifying: _isVerifying, onVerify: _verifyMosque),
                const SizedBox(height: 20), MosqueDetailsMapCard(mosque: mosque), MosqueDetailsMetaBlocks(mosque: mosque), const SizedBox(height: 18),
                MosqueLiveSection(mosqueId: mosque.id, currentUserId: auth is AuthAuthenticated ? auth.user.id : null, onRequireLogin: () => showMosqueLoginDialog(context, widget.mosqueId)),
                const SizedBox(height: 22),
                MosqueDetailsRatingCard(
                  isCheckingRating: _isCheckingRating, existingRating: _existingRating, userRating: _userRating,
                  onRatingChanged: (v) => setState(() => _userRating = v),
                  onSubmit: () {
                    final a = context.read<AuthBloc>().state;
                    if (a is! AuthAuthenticated) { showMosqueLoginDialog(context, widget.mosqueId); return; }
                    context.read<MosqueDetailsBloc>().add(SubmitMosqueRatingEvent(mosqueId: widget.mosqueId, rating: _userRating, userId: a.user.id));
                  },
                  onReport: () {
                    final a = context.read<AuthBloc>().state;
                    if (a is! AuthAuthenticated) { showMosqueLoginDialog(context, widget.mosqueId); return; }
                    showReportMosqueSheet(context, mosque: mosque, userId: a.user.id, reporterName: a.user.name);
                  },
                ),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}
