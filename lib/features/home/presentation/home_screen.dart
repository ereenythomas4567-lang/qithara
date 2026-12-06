import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common.dart';
import '../../hymns/domain/entities/hymn.dart';
import '../../notifications/presentation/notifications_controller.dart';
import 'home_controller.dart';

/// QITHARA home screen. Sections render only what the backend provides —
/// no placeholder hymn names or invented religious content.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final bool isArabic = l10n.isArabic;
    final AsyncValue<HomeState> state = ref.watch(homeControllerProvider);
    final HomeState? data = state.valueOrNull;
    final int unreadCount =
        ref.watch(unreadCountProvider).valueOrNull ?? 0;

    return Scaffold(
      body: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(homeControllerProvider.notifier).refresh(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverToBoxAdapter(child: _Header(unreadCount: unreadCount)),
                SliverToBoxAdapter(child: _SearchField()),
                ..._buildContent(context, l10n, data),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(
      BuildContext context, L10n l10n, HomeState? data) {
    if (data?.isLoading ?? false) {
      return const <Widget>[
        SliverToBoxAdapter(child: LinearProgressIndicator(minHeight: 2)),
      ];
    }
    if (data == null || data.hymns.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(message: l10n.emptyHome),
        ),
      ];
    }
    final List<Hymn> continueHymns = data.hymns
        .where((Hymn h) => data.continueIds.contains(h.id))
        .toList();
    return <Widget>[
      if (data.featured.isNotEmpty) ...<Widget>[
        SliverToBoxAdapter(
          child: SectionHeader(title: l10n.featured),
        ),
        SliverToBoxAdapter(
          child: _HymnCarousel(hymns: data.featured),
        ),
      ],
      if (data.categories.isNotEmpty) ...<Widget>[
        SliverToBoxAdapter(child: SectionHeader(title: l10n.categories)),
        SliverToBoxAdapter(
            child: _CategoryGrid(categories: data.categories)),
      ],
      if (continueHymns.isNotEmpty) ...<Widget>[
        SliverToBoxAdapter(
            child: SectionHeader(title: l10n.continueLearning)),
        SliverToBoxAdapter(child: _HymnCarousel(hymns: continueHymns)),
      ],
      SliverToBoxAdapter(
          child: SectionHeader(title: l10n.recentlyAdded)),
      SliverToBoxAdapter(child: _HymnCarousel(hymns: data.recent)),
      if (data.hymns.any((Hymn h) => h.audioAssets.isNotEmpty))
        SliverToBoxAdapter(
            child: SectionHeader(title: l10n.suggestions)),
      SliverToBoxAdapter(
        child: _HymnCarousel(
          hymns: data.hymns
              .where((Hymn h) => h.audioAssets.isNotEmpty)
              .toList(),
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: <Widget>[
          const _Logo(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.welcome,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  l10n.appTagline,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Stack(
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => context.go('/notifications'),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.deepRed,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.burgundy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Text(
          'ق',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextFormField(
        readOnly: true,
        onTap: () => context.go('/search'),
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: const Icon(Icons.mic_none_rounded),
        ),
      ),
    );
  }
}

class _HymnCarousel extends StatelessWidget {
  const _HymnCarousel({required this.hymns});

  final List<Hymn> hymns;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: hymns.length,
        separatorBuilder: (BuildContext _, int __) =>
            const SizedBox(width: 12),
        itemBuilder: (BuildContext _, int i) =>
            HymnCard(hymn: hymns[i]),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return SizedBox(
      height: 120,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (BuildContext _, int __) =>
            const SizedBox(width: 12),
        itemBuilder: (BuildContext _, int i) {
          final Category c = categories[i];
          return Card(
            child: InkWell(
              onTap: () => context.go(
                  '/category/${c.id}?title=${Uri.encodeComponent(c.displayName(isArabic: l10n.isArabic))}'),
              child: Container(
                width: 140,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.category_rounded,
                        color: AppColors.burgundy),
                    const SizedBox(height: 8),
                    Text(
                      c.displayName(isArabic: l10n.isArabic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
