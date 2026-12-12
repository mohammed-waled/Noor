# نور — تطبيق قراءة القرآن الكريم

تطبيق فلاتر عربي (RTL) لقراءة القرآن الكريم: قائمة السور، قراءة السورة بالآيات، تلاوة صوتية لكل آية، حفظ الآيات في المحفوظات، ومتابعة آخر موضع قراءة. البيانات كلها من [alquran.cloud](https://alquran.cloud/api) عبر `dio`، والتخزين المحلي بـ`shared_preferences`، وإدارة الحالة بـRiverpod، والتنقل بـ`go_router`.

## الفكرة

قارئ قرآن بسيط وهادي: تختار القارئ مرة واحدة، وتقرأ بخط مصحف واضح (Amiri)، وتحفظ الآيات اللي عايز ترجع لها، والتطبيق يفتكر آخر آية وقفت عندها. الواجهة كلها عربي RTL، وبتشتغل فاتح وغامق من نفس اللوحة اللونية (أخضر مُزرقّ + ذهبي).

## الشاشات (6)

| الشاشة | المسار | المحتوى |
| --- | --- | --- |
| الإعداد الأول مرة | `/onboarding` | اختيار القارئ من الـAPI + وضع العرض + حجم خط المصحف |
| الرئيسية | `/home` | متابعة القراءة، أرقام سريعة، اختصارات، سور مقترحة |
| السور | `/surahs` | فورم بحث بالاسم أو الرقم + قائمة 114 سورة |
| قراءة السورة | `/surahs/:number?ayah=` | الآيات بترقيم الصفحات + تلاوة + حفظ |
| المحفوظات | `/bookmarks` | شبكة الآيات المحفوظة مع الحذف والفتح |
| الإعدادات | `/settings` | الثيم، حجم الخط، القارئ، إعادة الإعداد |

## اللقطات

| الإعداد الأول | الرئيسية | السور |
| --- | --- | --- |
| ![](docs/screenshots/onboarding-light.png) | ![](docs/screenshots/home-light.png) | ![](docs/screenshots/surahs-light.png) |

| قراءة السورة | المحفوظات | الإعدادات |
| --- | --- | --- |
| ![](docs/screenshots/reader-light.png) | ![](docs/screenshots/bookmarks-light.png) | ![](docs/screenshots/settings-light.png) |

| الرئيسية (غامق) | قراءة (غامق) | المحفوظات (غامق) |
| --- | --- | --- |
| ![](docs/screenshots/home-dark.png) | ![](docs/screenshots/reader-dark.png) | ![](docs/screenshots/bookmarks-dark.png) |

> اللقطات من التطبيق شغال (بناء الـweb من نفس الكود) على مقاس موبايل 430×932.

## المتطلبات وكيف اتحققت

1. **6 شاشات + go_router + تمرير داتا + route guard**
   - كل المسارات في `lib/core/router/app_router.dart`.
   - تمرير كائن `Surah` من القائمة للقراءة عبر `state.extra`، ورقم الآية عبر `queryParameters`.
   - `redirect` في الراوتر بيمنع أي شاشة قبل ما المستخدم يخلص الإعداد الأول (`AppSession` + `refreshListenable`).
2. **Row / Column / Stack / ListView.builder / GridView** — كلهم مستخدمين فعليًا: `Stack` في كارت متابعة القراءة وشريط التلاوة، `GridView.count` للاختصارات و`GridView.builder` للمحفوظات، `ListView.builder` للسور والآيات. مفيش أي `overflow` (كل النصوص بـ`maxLines` + `ellipsis`، والقوائم بـ`Expanded`/`Flexible`).
3. **فورم** — `Form` + `GlobalKey<FormState>` + `TextFormField` في شاشة السور، برسايل تحقق عربية: رقم برّه 1..114، أو أقل من حرفين.
4. **dio على API حقيقي** — `lib/services/quran_api_service.dart` (النداءات كلها في service، مش في الويدجتس)، موديلات `fromJson` في `lib/models`، وحالات loading/error/empty في كل شاشة، و`ApiFailure.fromDio` بيترجم كل نوع `DioException` لرسالة عربية، وزرار «جرّب تاني» بيعمل `ref.invalidate`، وpagination حقيقية في شاشة القراءة (20 آية كل مرة + تحميل تلقائي عند الوصول لآخر القائمة).
5. **shared_preferences** — `lib/services/prefs_service.dart`: الثيم، حجم الخط، القارئ، المحفوظات، آخر موضع قراءة، وحالة الإعداد الأول. كلها بتفضل بعد إغلاق التطبيق.
6. **ThemeData** — كل الألوان في `lib/core/theme/app_colors.dart` والثيمين في `app_theme.dart` (فاتح وغامق من نفس اللوحة)، والخطوط مسجلة كـ`fontFamily` في `ThemeData` (Tajawal للواجهة، Amiri للمصحف).
7. **Image.asset** — `assets/images/noor_logo.png` مسجلة في `pubspec.yaml` ومستخدمة في الشعار وحالات الفراغ.

### جودة الكود

- فولدرز: `screens / widgets / models / services / providers / core`.
- ويدجتس صغيرة في `lib/widgets`، `const` و`super.key` في كل مكان، `_` للـState والـhelpers، و`dispose` لكل controller (`TextEditingController` و`ScrollController` و`AudioPlayer`)، وتسمية Dart قياسية، ومفيش كود ميت (flutter analyze نضيف).

## الحزم

| الحزمة | الاستخدام |
| --- | --- |
| `flutter_riverpod` | إدارة الحالة (Providers / StateNotifier) |
| `go_router` | التنقل والمسارات والـroute guard |
| `dio` | نداءات alquran.cloud |
| `shared_preferences` | التخزين المحلي |
| `just_audio` | تشغيل تلاوة الآية |
| `material_ui` | مكتبة ويدجتس Material |
| `flutter_lints` | قواعد التحليل |

## الـAPI

`https://api.alquran.cloud/v1`

- `GET /surah` — قائمة السور (114).
- `GET /surah/{number}/{reciterId}` — آيات السورة مع نص كل آية ورابط تلاوتها.
- `GET /edition?format=audio&language=ar` — القرّاء المتاحين.

## التشغيل

```bash
flutter pub get
flutter run
```

## البناء

```bash
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

والـAPK بيتبني كمان أوتوماتيك على GitHub Actions (`.github/workflows/build-apk.yml`) مع كل push على `main`، والملف بيتطلع كـartifact اسمه `noor-apk`.

## الهوية والأيقونة

- الهوية: أخضر `#123D2B`، كريمي `#F5EBDD`، ذهبي `#C6A568`، سيدج `#DCE5D7`.
- الخطوط: Aref Ruqaa للشعار والعناوين، Tajawal للواجهة، Amiri للمصحف.
- أيقونة التطبيق: مصحف داخل محراب بخط «نور»، في `mipmap-*` بكل الكثافات + `mipmap-anydpi-v26/ic_launcher.xml` كـadaptive icon (foreground = الرمز، background = `#123D2B`).

## الترخيص والفضل

- بيانات القرآن والتلاوات: [alquran.cloud](https://alquran.cloud/api).
- خط المصحف: Amiri، وخط الواجهة: Tajawal (Google Fonts، رخصة OFL).
