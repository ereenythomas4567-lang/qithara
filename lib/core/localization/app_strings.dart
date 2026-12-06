import 'package:flutter/widgets.dart';

/// Lightweight AR/EN localization without code generation, so the project
/// builds with plain `flutter run` and no build_runner step.
class L10n {
  const L10n(this.locale);

  final Locale locale;

  static L10n of(BuildContext context) =>
      L10n(Localizations.localeOf(context));

  bool get isArabic => locale.languageCode == 'ar';

  // Home
  String get appTagline =>
      isArabic ? 'ألحان وتراث القبطية الأرثوذكسية' : 'Coptic Orthodox hymns & heritage';
  String get welcome => isArabic ? 'أهلاً بك في قيثارة' : 'Welcome to QITHARA';
  String get searchHint =>
      isArabic ? 'ابحث عن لحن بالاسم...' : 'Search a hymn by name...';
  String get featured => isArabic ? 'الألحان المميزة' : 'Featured hymns';
  String get categories => isArabic ? 'الأقسام' : 'Categories';
  String get recentlyAdded => isArabic ? 'أضيف حديثاً' : 'Recently added';
  String get suggestions => isArabic ? 'اقتراحات للاستماع' : 'Listening suggestions';
  String get continueLearning => isArabic ? 'أكمل التعلم' : 'Continue learning';
  String get viewAll => isArabic ? 'عرض الكل' : 'View all';

  // Hymn detail
  String get listen => isArabic ? 'سماع اللحن' : 'Listen';
  String get learn => isArabic ? 'تعلم اللحن' : 'Learn';
  String get hazzat => isArabic ? 'الهزات' : 'Hazzat';
  String get description => isArabic ? 'الوصف' : 'Description';
  String get noDescription => isArabic ? 'لا يوجد وصف لهذا اللحن.' : 'No description for this hymn.';

  // Empty states
  String get emptySearch =>
      isArabic ? 'لا توجد نتائج مطابقة لبحثك.' : 'No results match your search.';
  String get emptyHome =>
      isArabic ? 'لم تُضف الألحان بعد. سيظهر المحتوى هنا تلقائياً عند توفره.' :
      'No hymns published yet. Content will appear here automatically once available.';
  String get emptyFavorites =>
      isArabic ? 'لم تُضف أي لحن إلى المفضلة بعد.' : 'No favorites yet.';
  String get emptyDownloads =>
      isArabic ? 'لا توجد ملفات تم تنزيلها.' : 'No downloaded files.';
  String get emptyNotifications =>
      isArabic ? 'لا توجد إشعارات.' : 'No notifications.';
  String get emptyHistory =>
      isArabic ? 'لا يوجد سجل مشاهدة أو استماع بعد.' : 'No watch or listen history yet.';
  String get offlineEmpty =>
      isArabic ? 'لا يوجد اتصال بالإنترنت، وأنت تعرض المحتوى المحفوظ.' :
      'You are offline. Showing saved content.';

  // Player
  String get playbackSpeed => isArabic ? 'سرعة التشغيل' : 'Playback speed';
  String get download => isArabic ? 'تنزيل' : 'Download';
  String get downloaded => isArabic ? 'تم التنزيل' : 'Downloaded';
  String get downloading => isArabic ? 'جارٍ التنزيل...' : 'Downloading...';
  String get deleteDownload => isArabic ? 'حذف التنزيل' : 'Delete download';
  String get nowPlaying => isArabic ? 'قيد التشغيل الآن' : 'Now playing';

  // Downloads manager
  String get downloads => isArabic ? 'التنزيلات' : 'Downloads';
  String get storageUsed => isArabic ? 'المساحة المستخدمة' : 'Storage used';
  String get cancelDownload => isArabic ? 'إلغاء التنزيل' : 'Cancel download';
  String get pauseDownload => isArabic ? 'إيقاف مؤقت' : 'Pause';
  String get resumeDownload => isArabic ? 'استئناف' : 'Resume';

  // Notifications
  String get notifications => isArabic ? 'الإشعارات' : 'Notifications';
  String get markAllRead => isArabic ? 'تعليم الكل كمقروء' : 'Mark all as read';
  String get notificationPrefs =>
      isArabic ? 'تفضيلات الإشعارات' : 'Notification preferences';

  // Settings
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get theme => isArabic ? 'الوضع' : 'Theme';
  String get themeLight => isArabic ? 'نهاري' : 'Light';
  String get themeDark => isArabic ? 'ليلي' : 'Dark';
  String get themeSystem => isArabic ? 'حسب النظام' : 'System';
  String get favorites => isArabic ? 'المفضلة' : 'Favorites';
  String get profile => isArabic ? 'حسابي' : 'My profile';
  String get savedContent => isArabic ? 'المحتوى المحفوظ' : 'Saved content';
  String get history => isArabic ? 'سجل المشاهدة والاستماع' : 'History';
  String get aboutQithara => isArabic ? 'عن قيثارة' : 'About QITHARA';
  String get privacyPolicy => isArabic ? 'سياسة الخصوصية' : 'Privacy policy';
  String get terms => isArabic ? 'الشروط والأحكام' : 'Terms and conditions';
  String get contactUs => isArabic ? 'اتصل بنا' : 'Contact us';
  String get connectionOffline =>
      isArabic ? 'لا يوجد اتصال بالإنترنت' : 'No internet connection';
  String get connectionBack =>
      isArabic ? 'عاد الاتصال بالإنترنت' : 'Back online';
  String get errorGeneric =>
      isArabic ? 'حدث خطأ. حاول مرة أخرى.' : 'Something went wrong. Please try again.';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get teamPlaceholder =>
      isArabic ? 'سيتم عرض فريق العمل هنا عند توفر البيانات.' :
      'Team members will be listed here once their details are provided.';
  String get programming =>
      isArabic ? 'تم برمجة التطبيق بواسطة توماس سامي.' :
      'Developed by Thomas Samy.';
  String get collaborator =>
      isArabic ? 'بالتعاون مع الأستاذ يوسف ماهر.' :
      'In collaboration with Mr. Yousef Maher.';
  String get demoDataNotice =>
      isArabic ? 'بيانات تجريبية لأغراض الاختبار فقط، وليست محتوى دينياً.' :
      'Technical demo data for testing only — not religious content.';
}
