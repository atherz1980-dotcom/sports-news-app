# نبض الرياضة | Nabd Sport

تطبيق أندرويد متكامل لأخبار الرياضة العربية والعالمية والمباريات اليومية بمعمارية **مجانية 100% (صفر تكلفة تشغيل)**:

- **`/scraper`**:
  - `index.js`: محرك تجميع RSS يعمل تلقائياً كل **20 دقيقة** عبر **GitHub Actions** (`update-news.yml`) ويحدّث `public/news.json` (آخر 100 خبر).
  - `update-matches.js`: محرك جلب المباريات والنتائج اليومية من مصادر مجانية بالكامل (ESPN Public Scoreboard + TheSportsDB fallback + دعم اختياري لـ `API_FOOTBALL_KEY`) ويعمل تلقائياً كل **30 دقيقة** عبر `update-matches.yml` ليحدّث `public/matches.json`.
- **`/app`**: تطبيق **Flutter** (أندرويد APK) باللغة العربية الكاملة (**RTL**)، الوضع الداكن افتراضياً مع التبديل للوضع الفاتح، خط `Cairo` مضمّن محلياً، 5 تبويبات (الرئيسية، المباريات، المصادر، المحفوظات، الإعدادات)، بحث فوري، بطاقات ذكية للأخبار بدون صور، تخزين مؤقت أوفلاين، وربط **Firebase Cloud Messaging (FCM)** بشكل آمن لا يكسر البناء.

## هيكل المشروع

```text
nabd-sport/
├── .github/workflows/
│   ├── update-news.yml                 # Cron Job كل 20 دقيقة لتحديث news.json
│   ├── update-matches.yml              # Cron Job كل 30 دقيقة لتحديث matches.json
│   └── build-apk.yml                   # بناء APK تلقائياً مع فك تشفير GOOGLE_SERVICES_JSON
├── public/
│   ├── news.json                       # آخر 100 خبر رياضي
│   └── matches.json                    # المباريات والنتائج اليومية
├── scraper/
│   ├── index.js                        # سكريبت الأخبار
│   ├── update-matches.js               # سكريبت المباريات والنتائج
│   └── sources.json                    # مصادر RSS القابلة للتعديل
├── docs/
│   └── FCM_SETUP.md                    # دليل تفعيل Firebase Cloud Messaging
└── app/                                # مشروع Flutter للأندرويد
```

## روابط البيانات المباشرة (Raw URLs)
- **الأخبار:** `https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/news.json`
- **المباريات:** `https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/matches.json`

## إعداد إشعارات Firebase (FCM) بأمان (دون كشف الملف في المستودع العام)

> **مهم أمنياً:** ملف `google-services.json` مضاف إلى `.gitignore` ولا يُرفع أبداً إلى GitHub مباشرة.

1. أنشئ مشروع Firebase باسم `nabd-sport` وفعّل **Cloud Messaging**.
2. أضف تطبيق Android بنفس المعرّف: `com.nabdsport.nabd_sport`.
3. حمّل `google-services.json` ثم ضعه محلياً في `app/android/app/google-services.json` (للبناء المحلي)، **أو** شفّره بـ Base64 وأضفه كـ GitHub Secret باسم `GOOGLE_SERVICES_JSON`:
   ```bash
   # على macOS / Linux
   base64 -w 0 app/android/app/google-services.json
   ```
   ثم أضف الناتج في:
   `GitHub Repo → Settings → Secrets and variables → Actions → New repository secret`
   باسم **`GOOGLE_SERVICES_JSON`**.
4. سيفكّ `build-apk.yml` الملف تلقائياً أثناء البناء ويمرر `--dart-define=ENABLE_FCM=true` ويفعّل Gradle plugin `com.google.gms.google-services`، فتعمل اشتراكات المواضيع التالية تلقائياً:
   - `breaking_news` (الأخبار العاجلة)
   - `saudi_league` (الدوري السعودي)
   - `european_leagues` (الدوريات الأوروبية)

## التشغيل والبناء المحلي
```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
للبناء مع تفعيل FCM محلياً (بعد وضع `app/android/app/google-services.json`):
```bash
flutter build apk --release --dart-define=ENABLE_FCM=true
```
