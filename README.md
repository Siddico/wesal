# Wesal | وصال

تطبيق مجتمعي مجاني (بدون إعلانات) يساعدك في اكتشاف أقرب **مساجد التراويح** التي يدعو فيها الإمام بتزويج الشباب، مع خريطة تفاعلية، حساب مسافة الطريق الفعلية، تفاعل حيّ للمصلين، وبطاقات Story جاهزة للمشاركة.

- **الموقع الرسمي:** https://wesal-mosques.web.app
- **سياسة الخصوصية:** https://wesal-mosques.web.app/privacy-policy.html
- **شروط الاستخدام:** https://wesal-mosques.web.app/terms.html
- **التواصل والدعم:** mohammedasiddiqdev@gmail.com

---

## المميزات الرئيسية

- **تصفح فوري (Guest Mode + أعضاء):** تصفح المساجد وحفظ المفضلة محلياً حتى بدون تسجيل دخول، مع مزامنة تلقائية عند تسجيل الدخول.
- **خريطة تفاعلية مجانية:** OpenStreetMap بدون مفاتيح مدفوعة، مع تحديد الموقع الذكي ومراعاة حالات GPS والأذونات، وحساب مسافة وزمن الطريق الفعلي.
- **بحث ذكي وفلاتر مرنة:** البحث باسم المسجد أو الحي أو المدينة، مع اختيار المدينة يدوياً وفلترة حسب الأقرب / الأعلى تقييماً / يدعو دائماً / مساجدي.
- **تفاصيل عملية للتراويح:** عدد الركعات (`8` / `20`)، المرافق (مصلى نساء، تكييف، مواقف...)، التقييم، والتوثيق المجتمعي.
- **تفاعل حيّ يومي:** زر «سأصلي هنا الليلة» بعداد لحظي، ومؤشر الزحام (هادئ / متوسط / مزدحم) لآخر ساعتين.
- **بطاقة Story جاهزة للمشاركة:** توليد صورة فاخرة بالهوية الكحلية والذهبية لمشاركتها مباشرة على WhatsApp Status و Instagram Story.
- **شارات المساهمين:** `مساهم نشط` ← `مضيف خيّر` ← `سفير وصال`.
- **نظام إشعارات متكامل:** مركز إشعارات داخل التطبيق يدعم السحب للحذف، وإعلانات عامة للجميع (مسجلين وضيوف)، وتنبيهات خاصة للإدارة.
- **لوحة إدارة متكاملة:** مراجعة المساجد المعلقة (موافقة / إخفاء مؤقت / رفض مع سبب / تعديل سريع / حذف)، إدارة البلاغات، وإرسال إعلانات عامة.
- **تجربة بصرية مريحة:** خط `Alexandria` مدمج محلياً (يعمل أوفلاين بدون تأخير)، وضع نهاري وداكن، وتصميم Glassy خفيف الأداء.

---

## التقنيات والهيكلة (Clean Architecture)

- **Framework:** Flutter (`Dart ^3.10.1`)
- **State Management:** `flutter_bloc`
- **Navigation & DI:** `go_router` + `get_it`
- **Backend (Free Spark Tier):** Firebase Auth, Cloud Firestore (مع قواعد أمان صارمة وفهارس مخصصة), Firebase Messaging, Firebase Hosting
- **Maps & Routing:** `flutter_map` + OpenStreetMap + `geolocator` + `geocoding`
- **Quality:** جميع ملفات `lib/` (`171` ملف Dart) مقسّمة بحد أقصى **`150` سطر لكل ملف**.

```text
lib/
├── config/routes/             # التوجيه والحماية (GoRouter guards)
├── core/                      # الثيم، الألوان، الودجتس المشتركة، الخدمات (Location, ErrorHandler)
└── features/
    ├── auth/                  # تسجيل الدخول، الملف الشخصي، لوحة الإدارة
    ├── legal/                 # شروط الاستخدام وسياسة الخصوصية
    ├── mosques/               # الاكتشاف، الخريطة، التفاصيل، الإضافة/التعديل، المفضلة، البلاغات، Story Share
    ├── notifications/         # معالجة الإشعارات ومركز الإشعارات
    └── onboarding/            # شاشة الترحيب لمرة واحدة
docs/                          # الموقع الرسمي + صفحات الخصوصية والشروط (Firebase Hosting)
infra/cloudflare-worker/       # Worker اختياري للإشعارات والتوقيع بدون أسرار في الكود
test/                          # اختبارات الوحدات والواجهات (18/18)
```

---

## التشغيل المحلي

```bash
# 1. تثبيت الحزم
flutter pub get

# 2. التحليل والاختبارات
flutter analyze --no-pub
flutter test --no-pub

# 3. التشغيل
flutter run
```

---

## بناء نسخة Android (Release)

1. أنشئ ملف التوقيع `android/app/upload-keystore.jks` محلياً باستخدام `keytool` (لا يُرفع أبداً إلى Git).
2. انسخ `android/key.properties.example` إلى `android/key.properties` وأضف بيانات التوقيع الخاصة بك.
3. لبناء نسخة المتجر (`.aab`):
   ```bash
   flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
   ```
4. لبناء APK صغير الحجم للمشاركة المباشرة (`--split-per-abi`):
   ```bash
   flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols
   ```

---

## الأمان والخصوصية

- لا يتم تخزين أي مفاتيح توقيع أو ملفات `key.properties` / `*.jks` / `service-account*.json` داخل المستودع.
- تطبيق قواعد صارمة في `firestore.rules`، وحماية النماذج والملفات الشخصية، ومنع تعديل الصلاحيات من العميل.
- الموقع الرسمي يعمل بخطوط محلية بالكامل مع ترويسات أمان صارمة (`CSP`, `HSTS`, `X-Frame-Options`, `X-Content-Type-Options`).
- للإبلاغ عن أي مشكلة أمنية: راجع `docs/.well-known/security.txt` أو راسلنا على `mohammedasiddiqdev@gmail.com`.

---

## الترخيص

جميع الحقوق محفوظة © 2026 **Wesal | وصال**.
