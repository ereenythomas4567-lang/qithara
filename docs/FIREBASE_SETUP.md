# QITHARA — Firebase / Push Notifications Setup

الحالة الافتراضية: **الإشعارات معطّلة** (`QITHARA_FIREBASE_ENABLED=false`).
التطبيق يعمل بالكامل بدونها ولا ينهار أبداً بسبب غياب إعدادات Firebase.

## خطوات التفعيل

1. أنشئ مشروعاً على Firebase Console وأضف تطبيقي Android (`app.qithara`) وiOS.
2. نزّل الملفات وضعها في المسارات الصحيحة:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
   (كلاهما مستثنى من git عمداً.)
3. Android: طبّق إضافتي Gradle:
   - `android/build.gradle`: `classpath 'com.google.gms:google-services:4.4.2'`
   - `android/app/build.gradle`: `apply plugin: 'com.google.gms.google-services'`
4. iOS: `cd ios && pod install`.
5. فعّل المتغير:
   ```bash
   --dart-define=QITHARA_FIREBASE_ENABLED=true
   ```
6. حمّل `firebase_options.dart` عبر `flutterfire configure` إذا رغبت في تهيئة
   صريحة، أو اعتمد على ملفات المنصات أعلاه (يستخدم الكود `Firebase.initializeApp()`
   بدون options — تعمل مع ملفات المنصات).

## الإرسال الآمن

- **لا تضع Server Key / FCM credentials في التطبيق أبداً.** الإرسال يتم من
  خادم لوحة التحكم فقط عبر FCM HTTP v1 API بحساب خدمة.
- الاشتراك في المواضيع من التطبيق: `news, new_hymns, new_videos,
  new_hazzat, app_updates, admin_messages` (يتحكم بها المستخدم من التفضيلات).

## شكل الحمولة (Data message)

```json
{
  "id": "notif_123",
  "type": "new_hymns",
  "title": "ألحان جديدة",
  "body": "تمت إضافة ألحان جديدة",
  "hymnId": "hymn_pik_athronos",
  "deepLink": "/hymn/hymn_pik_athronos"
}
```

عند الضغط: يفتح التطبيق المسار المرتبط إن وُجد (`DeepLinkNotifier`)، وتُحفظ
الرسالة في سجل الإشعارات المحلي.
