import 'package:firebase_auth/firebase_auth.dart';

String mapFirebaseAuthErrorMessage(FirebaseAuthException error) {
  return switch (error.code) {
    'user-not-found' => 'البريد الإلكتروني غير مسجل في النظام',
    'wrong-password' => 'كلمة المرور غير صحيحة',
    'email-already-in-use' => 'البريد الإلكتروني مسجل مسبقاً',
    'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة',
    'weak-password' => 'كلمة المرور ضعيفة. يجب أن تكون 6 أحرف على الأقل',
    'operation-not-allowed' => 'هذه العملية غير مفعّلة حالياً',
    'network-request-failed' => 'تحقق من اتصالك بالإنترنت',
    'too-many-requests' => 'تم تجاوز عدد المحاولات المسموحة. حاول لاحقاً',
    'user-disabled' => 'تم تعطيل هذا الحساب. تواصل مع الدعم الفني',
    'requires-recent-login' => 'لأمان حسابك، يرجى تسجيل الدخول مرة أخرى ثم إعادة المحاولة',
    'invalid-credential' => 'بيانات الدخول غير صحيحة',
    'account-exists-with-different-credential' => 'يوجد حساب مسجل بنفس البريد الإلكتروني بطريقة أخرى',
    'invalid-verification-code' => 'رمز التحقق غير صحيح. تأكد من الرقم وحاول مرة أخرى',
    'invalid-verification-id' || 'session-expired' => 'انتهت صلاحية رمز التحقق. اطلب رمزاً جديداً',
    'invalid-phone-number' => 'رقم الهاتف غير صحيح. تأكد من كود الدولة والرقم',
    'quota-exceeded' => 'تم تجاوز الحد المؤقت لرسائل التحقق. حاول لاحقاً',
    _ => 'حدث خطأ في تسجيل الدخول. حاول مرة أخرى',
  };
}

String mapFirebaseErrorMessage(FirebaseException error) {
  return switch (error.code) {
    'permission-denied' => 'ليس لديك صلاحية للقيام بهذه العملية',
    'unavailable' => 'الخدمة غير متاحة حالياً. حاول لاحقاً',
    'not-found' => 'البيانات المطلوبة غير موجودة',
    'already-exists' => 'البيانات موجودة مسبقاً',
    'cancelled' => 'تم إلغاء العملية',
    'data-loss' => 'حدث فقدان في البيانات',
    'deadline-exceeded' => 'انتهت مهلة العملية. حاول مرة أخرى',
    'resource-exhausted' => 'تم استنفاد الموارد المتاحة مؤقتاً',
    'failed-precondition' => 'تعذر إتمام العملية حالياً. يرجى المحاولة لاحقاً',
    'aborted' => 'تم إيقاف العملية مؤقتاً. حاول مرة أخرى',
    'out-of-range' => 'القيمة المدخلة خارج النطاق المسموح',
    'unimplemented' => 'هذه الميزة غير متاحة حالياً',
    'internal' => 'حدث خطأ داخلي في الخادم',
    _ => 'حدث خطأ في الخدمة. حاول مرة أخرى',
  };
}

String mapExceptionErrorMessage(Exception error) {
  final raw = error.toString().replaceFirst('Exception: ', '').trim();
  if (RegExp(r'[\u0600-\u06FF]').hasMatch(raw)) return raw;
  final m = raw.toLowerCase();
  if (m.contains('service_invalid') || m.contains('service_missing') || m.contains('play services')) {
    return 'تسجيل الدخول بحساب جوجل غير مدعوم على هذا الجهاز. يرجى استخدام البريد الإلكتروني.';
  } else if (m.contains('google_sign_in_cancelled') || m.contains('google sign in cancelled') || m.contains('canceled') || m.contains('cancelled')) {
    return 'تم إلغاء تسجيل الدخول بجوجل';
  } else if (m.contains('invalid-verification-code')) {
    return 'رمز التحقق غير صحيح';
  } else if (m.contains('no verification id') || m.contains('session-expired')) {
    return 'انتهت جلسة التحقق. اطلب رمزاً جديداً';
  } else if (m.contains('wrong-password')) {
    return 'كلمة المرور غير صحيحة';
  } else if (m.contains('user-not-found')) {
    return 'البريد الإلكتروني غير مسجل في النظام';
  } else if (m.contains('email-already-in-use')) {
    return 'البريد الإلكتروني مسجل مسبقاً';
  } else if (m.contains('invalid-email')) {
    return 'صيغة البريد الإلكتروني غير صحيحة';
  } else if (m.contains('weak-password')) {
    return 'كلمة المرور ضعيفة. يجب أن تكون 6 أحرف على الأقل';
  } else if (m.contains('too-many-requests')) {
    return 'تم تجاوز عدد المحاولات المسموحة. حاول لاحقاً';
  } else if (m.contains('requires-recent-login')) {
    return 'لأمان حسابك، يرجى تسجيل الدخول مرة أخرى ثم إعادة المحاولة';
  } else if (m.contains('apiexception: 10') || m.contains('sign_in_failed')) {
    return 'تعذر تسجيل الدخول بجوجل حالياً. حاول مرة أخرى';
  } else if (m.contains('network') || m.contains('connection')) {
    return 'تحقق من اتصالك بالإنترنت';
  } else if (m.contains('timeout')) {
    return 'انتهت مهلة الاتصال. حاول مرة أخرى';
  } else if (m.contains('already rated')) {
    return 'لقد قمت بتقييم هذا المسجد مسبقاً';
  } else if (m.contains('permission')) {
    return 'ليس لديك صلاحية للقيام بهذه العملية';
  } else if (m.contains('mosque not found')) {
    return 'المسجد غير موجود أو تم حذفه';
  } else if (m.contains('no user logged in')) {
    return 'لم يتم العثور على مستخدم مسجل';
  } else if (m.contains('invalid')) {
    return 'البيانات المدخلة غير صحيحة';
  }
  return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
}
