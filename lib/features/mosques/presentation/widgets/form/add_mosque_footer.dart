import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_bloc.dart';

class AddMosqueStickyFooter extends StatelessWidget {
  final bool isCheckingDuplicate;
  final bool isSuperAdmin;
  final VoidCallback onSubmit;

  const AddMosqueStickyFooter({
    super.key,
    required this.isCheckingDuplicate,
    this.isSuperAdmin = false,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: BlocBuilder<MosqueBloc, MosqueState>(
              builder: (context, state) {
                final isBusy = state is MosqueLoading || isCheckingDuplicate;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: isBusy ? null : onSubmit,
                        icon: isBusy
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(LucideIcons.send, size: 17),
                        label: Text(isBusy ? (isSuperAdmin ? 'جاري النشر...' : 'جاري الإرسال...') : (isSuperAdmin ? 'نشر المسجد مباشرة' : 'إرسال للمراجعة')),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isSuperAdmin ? 'سيظهر المسجد فوراً لكل المستخدمين' : 'يُراجع المسجد قبل ظهوره للجميع',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: palette.textSecondary),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
