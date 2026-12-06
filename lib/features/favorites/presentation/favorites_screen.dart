import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/common.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final FavoritesState state = ref.watch(favoritesControllerProvider);

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.favorites)),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.hymns.isEmpty
                ? EmptyState(message: l10n.emptyFavorites)
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 180,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: state.hymns.length,
                    itemBuilder: (BuildContext _, int i) => HymnCard(
                      hymn: state.hymns[i],
                    ),
                  ),
      ),
    );
  }
}

/// Favorite toggle used by detail screens and lists.
class FavoriteToggle extends ConsumerWidget {
  const FavoriteToggle({super.key, required this.hymnId});

  final String hymnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FavoritesState state = ref.watch(favoritesControllerProvider);
    final bool isFavorite = state.favoriteIds.contains(hymnId);
    return IconButton(
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFavorite ? const Color(0xFFA31621) : null,
      ),
      onPressed: () =>
          ref.read(favoritesControllerProvider.notifier).toggle(hymnId),
    );
  }
}
