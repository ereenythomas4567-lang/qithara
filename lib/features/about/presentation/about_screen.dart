import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';

/// About QITHARA. Team members are intentionally NOT invented — they are
/// rendered from [team] once the project owner supplies real names/roles.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  /// Supplied later by the project owner (spec section 13).
  /// Empty for now: the UI clearly says data is pending, nothing is faked.
  final List<({String name, String role})> team = const <({String name, String role})>[];

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.aboutQithara)),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            Center(
              child: Column(
                children: <Widget>[
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppColors.burgundy,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Center(
                      child: Text(
                        'ق',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'قيثارة',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.burgundy),
                  ),
                  Text(
                    'QITHARA • ${l10n.appTagline}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Item(
              title: l10n.isArabic ? 'البرمجة' : 'Programming',
              body: l10n.programming,
            ),
            _Item(
              title: l10n.isArabic ? 'بالتعاون مع' : 'Project collaborator',
              body: l10n.collaborator,
            ),
            _Item(
              title: l10n.isArabic ? 'فريق العمل' : 'Project team',
              body: team.isEmpty
                  ? l10n.teamPlaceholder
                  : team
                      .map((({String name, String role}) m) =>
                          '${m.name} — ${m.role}')
                      .join('\n'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
