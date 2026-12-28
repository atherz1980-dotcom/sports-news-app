# إعداد إشعارات Firebase Cloud Messaging (FCM)

تطبيق **نبض الرياضة** مجهّز مسبقاً لاستقبال الإشعارات الفورية عبر ميزة Feature Flag (`ENABLE_FCM`) بحيث ينجح بناء الـ APK دائماً حتى بدون ملف `google-services.json`.

## الملفات الجاهزة داخل المشروع
- `app/lib/core/config/feature_flags.dart` — يتحكم في تفعيل `ENABLE_FCM`.
- `app/lib/data/services/notification_service.dart` — العقد الأساسي (`NotificationService`) والتنفيذ المحلي الآمن (`LocalNotificationService`).
- `app/lib/data/services/fcm_notification_service.dart` — محوّل `FcmNotificationService` مع واجهة `FcmGateway` ومعالج الرسائل في الخلفية والواجهة (`nabdSportBackgroundMessageHandler`).

## خطوات التفعيل لاحقاً عند إنشاء مشروع Firebase
1. ضع ملف `google-services.json` داخل المسار:
   `app/android/app/google-services.json`
2. أضف الحزمتين داخل `app/pubspec.yaml`:
   ```yaml
   firebase_core: ^3.10.0
   firebase_messaging: ^15.2.0
   ```
3. أنشئ ملف محوّل يطبّق `FcmGateway` يستدعي `Firebase.initializeApp()` و`FirebaseMessaging.instance` ثم مرّره إلى `NotificationServiceFactory.create(...)` في `app/lib/main.dart`.
4. شغّل البناء مع تفعيل العلم:
   ```bash
   flutter build apk --release --dart-define=ENABLE_FCM=true
   ```
