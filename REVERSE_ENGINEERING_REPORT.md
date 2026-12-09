# تقرير الهندسة العكسية الشامل — تطبيق AtheerToon (v2.1.0 / Build 43)

## 1. ملخص تنفيذي ومقارنة الملفين المرفقين

تم فحص ومقارنة الملفين المرفقين باستخدام أدوات **REA MCP** (`inspect_artifact`, `inspect_analysis_view`, `decode_android_resources`) وتحليل حزمة Flutter/Dart المدمجة:

| الخاصية | `AtheerToon_2.1.0.apks` | `AtheerToon_2.1.0_apks_kill.apk` |
| :--- | :--- | :--- |
| **النوع** | حزمة Android App Bundle مقسمة (Split APKs) | APK موحد معاد تجميعه |
| **الحجم** | 23,978,669 بايت (مضغوط) / 47,077,832 بايت (غير مضغوط) | 47,167,773 بايت |
| **المكونات** | 7 ملفات: `base.apk`, `split_config.arm64_v8a.apk`, `split_config.{ar,en,es,fr}.apk`, `split_config.xhdpi.apk` | 419 مدخلاً مدمجاً في ملف واحد |
| **تطابق `libapp.so`** | `sha256: 859633c9284c...` | **مطابق 100%** (`sha256: 859633c9284c...`) |
| **التعديلات المكتشفة** | الحزمة الأصلية الموزعة من المتجر (`com.android.vending.splits`) | حقن `bin.mt.signature.KillerApplication` + `assets/SignatureKiller/origin.apk` + `libSignatureKiller.so` + `classes4.dex` + ترويسة ZIP معدلة (Ambiguous archive) |
| **معلومات الحزمة** | `com.atheertoon.app` — v2.1.0 (43) — minSdk 32 / targetSdk 36 | `com.atheertoon.app` — v2.1.0 (43) — minSdk 32 / targetSdk 36 |

> **ملاحظة تقنية حول REA JADX**: تعذر تشغيل مزود JADX داخل REA بسبب اختلاف إصدار الجسر (`Expected engine 0.8.0; JAR reported 0.7.1`)، لكن لأن التطبيق مبني بالكامل بـ **Flutter (Dart AOT)**، فإن المنطق البرمجي الفعلي موجود في `lib/arm64-v8a/libapp.so` و`assets/flutter_assets/` وقد تم تحليلهما بالكامل.

---

## 2. البنية التقنية والتبعيات (Tech Stack)

- **إطار العمل**: Flutter (`flutterEmbedding: 2`, Dart `3.13.5 stable`)
- **اسم الحزمة البرمجية الداخلية**: `package:atheer_app/` (تضم **537 ملف Dart**)
- **إدارة الحالة**: `flutter_bloc`, `bloc`, `equatable`, `provider`, `rxdart`
- **التنقل والروابط العميقة**: `go_router`, `app_links_platform_interface`
- **الشبكات والوقت الحقيقي**: `dio`, `http`, `centrifuge` (Centrifugo WebSocket للدردشة الحية), `web_socket_channel`, `connectivity_plus`
- **التخزين المحلي والتخزين المؤقت**: `hive`, `hive_flutter`, `sqflite`, `flutter_secure_storage`, `cached_network_image`, `flutter_cache_manager`
- **الوسائط والواجهة**: `lottie` (13 ملف أنيميشن)، `audioplayers` (23 ملف صوتي WAV)، `screen_brightness`, `smooth_page_indicator`, `visibility_detector`, `webview_flutter_android`
- **الخدمات السحابية والإعلانات**: `firebase_core`, `firebase_analytics`, `firebase_crashlytics`, `firebase_messaging`, `google_sign_in`, `google_mobile_ads` (AdMob + Unity Ads + Meta Audience Network), `in_app_purchase` (Play Billing 8.0.0)

### النقاط النهائية المكتشفة (Endpoints)
- **API**: `https://api.atheertoon.com/api/v1` (مثل `/api/v1/auth/google`, `/api/v1/public/manhwas`, `/api/v1/public/promotions/active`, `/api/v1/user/`)
- **CDN**: `https://cdn.atheertoon.com`
- **الويب والروابط العميقة**: `https://app.atheertoon.com`, `https://atheertoon.com`, والمخططات المخصصة `atheer://` و `atheertoon://`
- **المسارات العميقة المدعومة**: `/work`, `/manhwa`, `/w`, `/list`, `/l`, `/chapter`, `/c`, `/users`, `/user`, `/u`, `/notifications`, `/home`, `/new-for-you`, `/manga`, `/comments`

---

## 3. خريطة الوحدات والمميزات المستخرجة (537 ملف Dart)

1. **الرئيسية والاستكشاف (`features/home/`, `features/search/`)**:
   - شريط السلايدر الرئيسي، متابعة القراءة، الأعمال الرائجة، قسم "لك"، تخصيص القوائم، البحث الموحد (الأعمال، التصنيفات، القراء).
2. **تفاصيل العمل والقارئ الذكي (`features/manhwa/`, `features/reader/`)**:
   - `SmartReaderScreen` مع `ReaderBloc`: وضع القراءة الطولية (Webtoon) والأفقية، التكبير، التحكم بالسطوع، مناطق اللمس، التحميل المسبق للفصول، حفظ التقدم تلقائياً.
3. **التحميل والقراءة بدون إنترنت (`features/offline/`, `core/services/download_*`)**:
   - خدمة تحميل بالخلفية (`DownloadForegroundService` بنوع `dataSync`)، طابور التحميل، سياسة التخزين وتوفير البيانات.
4. **الرفيق التفاعلي "وميض" والألعاب المصغرة (`core/companion/`, `features/companion/`)**:
   - شخصية Wameed برسم مخصص ومشاعر وحوارات، نظام الترابط والسلسلة اليومية، خزانة ملابس ومؤثرات صوتية، و8 ألعاب مصغرة (`crystal_tower`, `ember_catch`, `rune_echo`, `spark_catch`, `spark_dash`, `spark_merge`, `tic_tac`, `twin_cards`).
5. **المجتمع والدردشة الحية (`features/community/`, `features/chat/`)**:
   - أخبار المجتمع، النقاشات الأسبوعية، اقتراحات الأعمال، التعليقات والردود، الدردشة الفورية عبر `centrifuge` مع قاعدة بيانات محلية `sqflite`.
6. **القوائم والملف الشخصي والسمات (`features/lists/`, `features/profile/`, `theme/`)**:
   - قوائم مخصصة، شارات، إطارات الصور الرمزية، أنماط الأسماء (12 خطاً عربياً مزخرفاً + عائلة Cairo)، اشتراكات VIP، ونظام سمات متعدد (`AppThemeBuilder` + `AppColors`).

---

## 4. هيكل مشروع إعادة البناء النظيف (`atheertoon_rebuild`)

تم بناء مشروع Flutter نظيف وكامل في المجلد الحالي يحاكي البنية والمميزات الرئيسية مع وضع المعاينة المحلي (Demo Catalog) لتشغيل التطبيق مباشرة دون الحاجة لخادم خارجي:

- `lib/main.dart` — نقطة الدخول مع دعم اللغة العربية RTL و`MultiProvider`
- `lib/theme/` — نظام السمات (`defaultDark`, `amoledMidnight`, `crimsonNight`, `emeraldAbyss`)
- `lib/core/` — النماذج، المستودعات، العميل الشبكي `Dio`، الموجه `GoRouter`، وويدجت الرفيق التفاعلي `WameedCompanionWidget`
- `lib/features/` — شاشات: الرئيسية، البحث، تفاصيل المانهوا، القارئ الذكي، المجتمع، الدردشة، قوائمي، مركز الأوفلاين، شاشة وميض مع لعبة X-O، والملف الشخصي والإعدادات
- `android/` — إعدادات Gradle 8.3.2، `AndroidManifest.xml` نظيف بدون `KillerApplication`، وأيقونة متكيفة
- `.github/workflows/build.yml` — مسار GitHub Actions آلي لبناء وفحص التطبيق

---

## 5. طريقة التجميع والبناء (محلياً وعبر GitHub Actions)

### أ) البناء محلياً (على جهازك أو حاسوبك)
1. تأكد من تثبيت **Flutter SDK** و**Java 17** و**Android SDK**.
2. نفّذ الأوامر التالية داخل مجلد المشروع:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter build apk --release --split-per-abi
   ```
3. ستجد ملفات APK النهائية في:
   `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`

### ب) البناء التلقائي عبر GitHub Actions
تم تضمين ملف [`.github/workflows/build.yml`](.github/workflows/build.yml) الجاهز:
1. ارفع هذا المجلد إلى مستودع GitHub جديد (على فرع `main` أو `master`).
2. سينطلق البناء تلقائياً في تبويب **Actions**، أو يمكنك تشغيله يدوياً عبر زر **Run workflow** واختيار نوع البناء (`apk` أو `appbundle` أو `both`).
3. بعد انتهاء الخطوات، حمّل الملفات الجاهزة من قسم **Artifacts**:
   - `atheertoon-release-apks` (ملفات APK مقسمة وموحدة)
   - `atheertoon-release-aab` (حزمة Google Play AAB)
