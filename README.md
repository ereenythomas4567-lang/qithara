# QITHARA — قيثارة

تطبيق تعليمي وروحي للألحان والتراث القبطي الأرثوذكسي.
**Flutter • Android • iOS • Offline-First • Cloud-Connected**

> ملاحظة صادقة قبل أي شيء: هذا المستودع يحتوي **الكود المصدري الكامل للتطبيق**،
> لكن **لا يوجد محتوى ديني مُخترَع داخله** (لا أسماء ألحان، ولا تسجيلات، ولا أوراق هزات).
> كل المحتوى يأتي من **QITHARA ADMIN PANEL** عبر الـ API الموثّق في
> [docs/API.md](docs/API.md). قبل ربط الخادم، يعمل التطبيق كاملاً في وضع
> Offline ويعرض حالات فارغة واضحة.

## المزايا

| الميزة | الحالة |
|---|---|
| الرئيسية (بحث، مميزة، أقسام، أحدث، أكمل التعلم، اقتراحات) | ✅ مُنفّذة — تُغذّى من الـ API فقط |
| البحث بالعربية مع تطبيع الحروف والتشكيل (بيك اثرونوس) | ✅ مُنفّذ (أونلاين + أوفلاين) |
| سماع اللحن (Audio Player، سرعة، خلفية، شاشة القفل، تنزيل) | ✅ مُنفّذ (`just_audio` + `just_audio_background`) |
| تعلم اللحن (فيديو، سرعة، حفظ الموضع، استكمال) | ✅ مُنفّذ (`video_player`) |
| الهزات (صور Zoom/Full-screen، تنقل صفحات، PDF، تنزيل) | ✅ مُنفّذ (`photo_view`, `flutter_pdfview`) |
| نظام Offline-First (SQLite + ملفات محلية + مزامنة عند العودة) | ✅ مُنفّذ |
| مدير التنزيلات (تقدم، إلغاء، حذف، حجم، مساحة) | ✅ مُنفّذ |
| المفضلة (محلية + طابور مزامنة للحساب) | ✅ مُنفّذ |
| مركز الإشعارات (سجل، مقروء/غير مقروء، حذف، Deep Linking، تفضيلات) | ✅ مُنفّذ — يفعّل بعد إعداد Firebase |
| الملف الشخصي والإعدادات (لغة AR/EN، وضع ليلي/نهاري، تخزين) | ✅ مُنفّذ |
| عن قيثارة (توماس سامي، يوسف ماهر، بيانات الفريق تُضاف لاحقاً كما هي) | ✅ مُنفّذ |

## التشغيل السريع

```bash
flutter pub get
flutter create . --org app.qithara --platforms android,ios   # يولّد مجلدات android/ ios/ (مطلوب مرة واحدة)
flutter run
```

بدون `QITHARA_API_BASE_URL` يعمل التطبيق في وضع Offline بالكامل.
لربط الخادم وFirebase راجع [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md) و[docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).

## التوثيق

- [docs/SETUP.md](docs/SETUP.md) — التثبيت والبناء لـ Android/iOS
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — المعمارية والطبقات
- [docs/API.md](docs/API.md) — عقد الـ API الكامل للوحة التحكم
- [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) — الإشعارات
- [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md) — إعدادات البيئة
- [docs/TESTING_REPORT.md](docs/TESTING_REPORT.md) — الاختبارات وما لم يُنفَّذ بعد

## الأمان

- لا توجد أي مفاتيح أو أسرار داخل الكود.
- صلاحيات الكتابة والإشعارات الإدارية على الخادم فقط (لا يمكن للمستخدم تعديل المحتوى).
- مفاتيح التوقيع و`google-services.json` مستثناة من git.
