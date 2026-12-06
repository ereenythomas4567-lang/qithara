# QITHARA — Environment Configuration

لا ملف `.env` يُقرأ في وقت التشغيل — القيم تُمرَّر وقت البناء عبر
`--dart-define` (آمن، ولا يمكن استخراج أسرار منها لأن التطبيق لا يحتوي أسراراً أصلاً).

| المتغير | افتراضي | الوصف |
|---|---|---|
| `QITHARA_API_BASE_URL` | *(فارغ)* | عنوان خادم لوحة التحكم. فارغ = وضع Offline كامل |
| `QITHARA_FIREBASE_ENABLED` | `false` | لا تفعّله إلا بعد docs/FIREBASE_SETUP.md |
| `QITHARA_FLAVOR` | `dev` | dev / staging / production |

## أمثلة

```bash
# تطوير بدون خادم (Offline)
flutter run

# تطوير متصل بخادم staging
flutter run --dart-define=QITHARA_API_BASE_URL=https://staging-api.qithara.example.com

# إنتاج
flutter build appbundle \
  --dart-define=QITHARA_API_BASE_URL=https://api.qithara.example.com \
  --dart-define=QITHARA_FIREBASE_ENABLED=true \
  --dart-define=QITHARA_FLAVOR=production
```

## الأسرار
- مفاتيح FCM/الخادم تعيش على خادم لوحة التحكم فقط.
- مفاتيح التوقيع: `android/key.properties` + keystore — محلية فقط.
- CI/CD: مرّر القيم كـ secrets في إعدادات الـ pipeline، ليس في الملفات.
