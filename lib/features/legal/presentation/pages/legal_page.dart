import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/legal/data/legal_content.dart';

enum LegalDocumentType { terms, privacy }

/// Clean, editorial Privacy Policy & Terms of Service screen.
class LegalPage extends StatelessWidget {
  final LegalDocumentType type;
  const LegalPage({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isPrivacy = type == LegalDocumentType.privacy;
    final title = isPrivacy ? 'سياسة الخصوصية' : 'شروط الاستخدام';
    final intro = isPrivacy
        ? 'خصوصيتك أولوية. نوضح هنا بإيجاز كيف نتعامل مع بياناتك داخل التطبيق.'
        : 'باستخدامك التطبيق فأنت توافق على هذه القواعد البسيطة للحفاظ على جودة المجتمع.';
    final sections = isPrivacy ? privacyLegalSections : termsLegalSections;

    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Row(children: [
                Icon(LucideIcons.clock, size: 14, color: palette.gold),
                const SizedBox(width: 6),
                Text('آخر تحديث: ديسمبر 2026', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: palette.textSecondary)),
              ]),
              const SizedBox(height: 12),
              Text(intro, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: palette.textPrimary, height: 1.6)),
              const SizedBox(height: 20),
              Divider(color: palette.border),
              for (var i = 0; i < sections.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34, height: 34, margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(color: palette.goldSoft, borderRadius: BorderRadius.circular(10)),
                        child: Icon(sections[i].icon, size: 17, color: palette.gold),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sections[i].title, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(
                              sections[i].body,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.textSecondary, height: 1.65),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < sections.length - 1) Divider(color: palette.border),
              ],
              const SizedBox(height: 16),
              Divider(color: palette.border),
              const SizedBox(height: 16),
              Row(children: [
                Icon(LucideIcons.mail, size: 16, color: palette.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('للتواصل والدعم: mohammedasiddiqdev@gmail.com',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary)),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
