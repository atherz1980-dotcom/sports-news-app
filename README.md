# نبض الرياضة | Nabd Sport

تطبيق أندرويد متكامل لأخبار الرياضة العربية والعالمية بمعمارية **مجانية 100% (صفر تكلفة تشغيل)**:

- **`/scraper`**: محرك تجميع RSS مكتوب بلغة Node.js يعمل تلقائياً كل **20 دقيقة** عبر **GitHub Actions**، ينظف الأخبار ويزيل المكرر ويستخرج الصور ثم يحدّث `public/news.json` (آخر 100 خبر).
- **`/app`**: تطبيق **Flutter** (أندرويد APK) باللغة العربية الكاملة (**RTL**)، الوضع الداكن افتراضياً مع إمكانية التبديل للوضع الفاتح، خط `Cairo`، تخزين مؤقت محلي للعمل أوفلاين، وحفظ المفضلة محلياً، مع فتح المقالات عبر **In-App Browser / Chrome Custom Tabs** احتراماً لحقوق النشر.

## هيكل المشروع

```text
nabd-sport/
├── .github/workflows/update-news.yml   # Cron Job كل 20 دقيقة لتحديث news.json
├── public/news.json                    # آخر 100 خبر بصيغة JSON موحدة
├── scraper/
│   ├── index.js                        # سكريبت جلب وتنظيف وفرز الأخبار
│   ├── sources.json                    # قائمة مصادر RSS القابلة للتعديل
│   ├── package.json
│   └── package-lock.json
└── app/                                # مشروع Flutter للأندرويد
    ├── lib/
    │   ├── core/                       # الثيم، الألوان، الثوابت، الأدوات
    │   ├── data/                       # النماذج، الخدمات، المستودعات، جاهزية FCM
    │   └── ui/                         # الشاشات والمكونات وإدارة الحالة (MVVM)
    └── android/                        # إعدادات بناء APK
```

## التشغيل السريع

### 1) تشغيل المحرك محلياً (`/scraper`)
```bash
cd scraper
npm install
node index.js
```

### 2) تحديث رابط `news.json` في التطبيق
الرابط مضبوط تلقائياً داخل `app/lib/core/constants/app_constants.dart`:
```dart
static const String newsFeedUrl =
    'https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/news.json';
```

### 3) بناء ملف APK النهائي (`/app`)
```bash
cd app
flutter pub get
flutter build apk --release
```
أو عبر تمرير رابط مخصص وقت البناء بدون تعديل الكود:
```bash
flutter build apk --release \
  --dart-define=NEWS_FEED_URL=https://raw.githubusercontent.com/atherz1980-dotcom/sports-news-app/main/public/news.json
```
ملف الـ APK الناتج سيكون في:
`app/build/app/outputs/flutter-apk/app-release.apk`
