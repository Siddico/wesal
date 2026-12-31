import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LegalSection {
  final IconData icon;
  final String title;
  final String body;
  const LegalSection({required this.icon, required this.title, required this.body});
}

const privacyLegalSections = <LegalSection>[
  LegalSection(
    icon: LucideIcons.mapPin,
    title: 'استخدام الموقع الجغرافي',
    body: 'نستخدم موقعك الحالي فقط أثناء فتح التطبيق لعرض أقرب المساجد وحساب المسافة إليها، ولا نخزّن خط سيرك أو نشاركه مع أي جهة إعلانية.',
  ),
  LegalSection(
    icon: LucideIcons.userCheck,
    title: 'بيانات الحساب',
    body: 'عند إنشاء حساب نحتفظ بالاسم والبريد الإلكتروني لتمكينك من إضافة المساجد، التقييم، التأكيد المجتمعي، وحفظ المفضلة.',
  ),
  LegalSection(
    icon: LucideIcons.shieldCheck,
    title: 'الأمان وعدم وجود إعلانات',
    body: 'التطبيق خالٍ تماماً من الإعلانات ولا نبيع بيانات المستخدمين أبداً. تُحمى البيانات عبر خوادم سحابية مشفّرة وتقنيات أمان متقدمة.',
  ),
  LegalSection(
    icon: LucideIcons.trash2,
    title: 'حذف الحساب والبيانات',
    body: 'يمكنك حذف حسابك وبياناتك الشخصية في أي وقت مباشرة من صفحة «حسابي ← حذف الحساب نهائياً».',
  ),
];

const termsLegalSections = <LegalSection>[
  LegalSection(
    icon: LucideIcons.landmark,
    title: 'دقة بيانات المساجد',
    body: 'البيانات المضافة من المستخدمين تخضع لمراجعة الإدارة وتأكيد المجتمع، لذا يُرجى تحرّي الدقة والأمانة عند إضافة أي مسجد أو تقييم.',
  ),
  LegalSection(
    icon: LucideIcons.circleCheck,
    title: 'السلوك المسؤول',
    body: 'يُمنع إضافة محتوى مضلّل أو مساجد وهمية أو تعليقات غير لائقة، وتحتفظ الإدارة بحق إزالة أي محتوى مخالف أو تعطيل الحساب المسيء.',
  ),
  LegalSection(
    icon: LucideIcons.map,
    title: 'خدمات الخرائط الخارجية',
    body: 'عند اختيار «الاتجاهات» يتم فتح تطبيق الخرائط المثبت على جهازك وفقاً لشروط استخدامه وسياسة خصوصيته الخاصة.',
  ),
  LegalSection(
    icon: LucideIcons.refreshCw,
    title: 'تحديث الشروط',
    body: 'قد نقوم بتحديث هذه الشروط عند إضافة ميزات جديدة، وسيظهر تاريخ آخر تحديث أعلى هذه الصفحة دائماً.',
  ),
];
