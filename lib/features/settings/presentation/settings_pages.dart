import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';

/// Privacy policy / terms / contact pages. The copy below is a factual
/// description of how the app behaves; final legal text must be supplied
/// by the project owner before store release.
class LegalPageScreen extends StatelessWidget {
  const LegalPageScreen({super.key, required this.page});

  final String page;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    final (String title, List<String> paragraphs) = _content(l10n);

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: paragraphs
              .map<Widget>(
                (String p) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    p,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  (String, List<String>) _content(L10n l10n) {
    switch (page) {
      case 'privacy':
        return (
          l10n.privacyPolicy,
          <String>[
            l10n.isArabic
                ? 'يعمل تطبيق قيثارة وفق نموذج Offline-First: يُخزَّن المحتوى الذي تنزّله على جهازك فقط، ولا تُجمع أي بيانات شخصية ما لم تُنشئ حساباً اختيارياً.'
                : 'QITHARA works offline-first: content you download is stored on your device only, and no personal data is collected unless you create an optional account.',
            l10n.isArabic
                ? 'تُستخدم الإشعارات (Firebase Cloud Messaging) فقط لإبلاغك بالمحتوى الجديد، ويمكنك تعطيلها من الإعدادات.'
                : 'Notifications (Firebase Cloud Messaging) are used only to inform you about new content and can be disabled in settings.',
            l10n.isArabic
                ? 'لن يُشارك أي من بياناتك مع أطراف ثالثة.'
                : 'None of your data is shared with third parties.',
          ],
        );
      case 'terms':
        return (
          l10n.terms,
          <String>[
            l10n.isArabic
                ? 'جميع التسجيلات الصوتية والمرئية وأوراق الهزات مملوكة لأصحابها، وقد أُضيفت للتطبيق من مصادر مصرّح بها فقط.'
                : 'All audio, video and hazzat sheet files belong to their owners and were added to the app from authorized sources only.',
            l10n.isArabic
                ? 'يُمنع إعادة نشر محتوى التطبيق تجارياً دون إذن أصحابه.'
                : 'Commercial redistribution of app content without the owners\u2019 permission is prohibited.',
          ],
        );
      default:
        return (
          l10n.contactUs,
          <String>[
            l10n.isArabic
                ? 'للتواصل مع فريق قيثارة، سيتم توفير وسائل التواصل الرسمية هنا.'
                : 'Official QITHARA contact channels will be provided here.',
          ],
        );
    }
  }
}
