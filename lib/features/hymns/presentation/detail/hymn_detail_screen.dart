import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import 'hymn_detail_controller.dart';

/// Hymn detail: title, optional description, optional image (admin-provided
/// only), the owning category, and the three main options:
/// Listen / Learn / Hazzat.
class HymnDetailScreen extends ConsumerWidget {
  const HymnDetailScreen({super.key, required this.hymnId});

  final String hymnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final HymnDetailState state = ref.watch(hymnDetailControllerProvider(hymnId));

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (state.notFound || state.hymn == null) {
      return Directionality(
        textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(),
          body: EmptyState(
            message: l10n.emptySearch,
            action: FilledButton(
              onPressed: () =>
                  ref.read(hymnDetailControllerProvider(hymnId).notifier).load(),
              child: Text(l10n.retry),
            ),
          ),
        ),
      );
    }

    final hymn = state.hymn!;
    final bool isArabic = l10n.isArabic;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              pinned: true,
              expandedHeight: 220,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
                title: Text(
                  hymn.title(isArabic: isArabic),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
                background: hymn.imageUrl != null
                    ? _AdminProvidedImage(url: hymn.imageUrl!)
                    : Container(color: AppColors.burgundy),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (state.category != null)
                      Chip(
                        avatar: const Icon(Icons.category_rounded, size: 18),
                        label: Text(
                          state.category!.displayName(isArabic: isArabic),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      hymn.title(isArabic: isArabic),
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hymn.description(isArabic: isArabic) ?? l10n.noDescription,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    _OptionCard(
                      icon: Icons.headphones_rounded,
                      title: l10n.listen,
                      subtitle: _countLabel(
                          hymn.audioAssets.length, l10n.isArabic, 'audio'),
                      enabled: hymn.audioAssets.isNotEmpty,
                      onTap: () => context.go('/hymn/$hymnId/listen'),
                    ),
                    const SizedBox(height: 12),
                    _OptionCard(
                      icon: Icons.play_circle_rounded,
                      title: l10n.learn,
                      subtitle: _countLabel(
                          hymn.videoAssets.length, l10n.isArabic, 'video'),
                      enabled: hymn.videoAssets.isNotEmpty,
                      onTap: () => context.go('/hymn/$hymnId/learn'),
                    ),
                    const SizedBox(height: 12),
                    _OptionCard(
                      icon: Icons.auto_stories_rounded,
                      title: l10n.hazzat,
                      subtitle: _countLabel(
                          hymn.hazzatImages.length + hymn.documents.length,
                          l10n.isArabic,
                          'hazzat'),
                      enabled:
                          hymn.hazzatImages.isNotEmpty || hymn.documents.isNotEmpty,
                      onTap: () => context.go('/hymn/$hymnId/hazzat'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _countLabel(int count, bool isArabic, String kind) {
    if (count == 0) {
      return switch (kind) {
        'audio' => isArabic ? 'لا توجد ملفات صوتية' : 'No audio files',
        'video' => isArabic ? 'لا توجد فيديوهات' : 'No videos',
        _ => isArabic ? 'لا توجد أوراق' : 'No sheets',
      };
    }
    return isArabic ? '$count ملفات' : '$count files';
  }
}

class _AdminProvidedImage extends StatelessWidget {
  const _AdminProvidedImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ColoredBox(
          color: AppColors.burgundy,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder:
                (BuildContext _, Object __, StackTrace? ___) =>
                    const SizedBox.shrink(),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Colors.transparent, Colors.black54],
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: enabled
                      ? AppColors.burgundy
                      : AppColors.textSecondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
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
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: enabled
                    ? AppColors.burgundy
                    : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
