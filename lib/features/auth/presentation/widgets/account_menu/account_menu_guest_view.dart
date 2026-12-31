import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/theme_mode_selector.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_shared.dart';

class AccountMenuGuestView extends StatelessWidget {
  final BuildContext parentContext;
  const AccountMenuGuestView({super.key, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const AppLogoMark(size: 50),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مرحباً بك في ${AppStrings.appName}', style: Theme.of(context).textTheme.titleLarge),
                  Text('سجّل دخولك لإضافة المساجد والتقييم', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            if (parentContext.mounted) parentContext.push(AppRoutes.login);
          },
          icon: const Icon(LucideIcons.logIn, size: 18),
          label: const Text('تسجيل الدخول'),
        ),
        const SizedBox(height: 16),
        const ThemeModeSelector(),
        const SizedBox(height: 12),
        AccountMenuLegalRow(parentContext: parentContext),
      ],
    );
  }
}
