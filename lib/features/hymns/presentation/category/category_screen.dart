import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/hymn.dart';

/// All hymns of one category (server-driven; empty when none exist).
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  final String categoryId;
  final String categoryTitle;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  late Future<List<Hymn>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Hymn>> _load() async {
    final List<Hymn> all = await ref.read(hymnRepositoryProvider).getHomeFeed();
    return all.where((Hymn h) => h.categoryId == widget.categoryId).toList();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.categoryTitle)),
        body: FutureBuilder<List<Hymn>>(
          future: _future,
          builder:
              (BuildContext _, AsyncSnapshot<List<Hymn>> snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<Hymn> hymns = snapshot.data ?? <Hymn>[];
            if (hymns.isEmpty) {
              return EmptyState(message: l10n.emptySearch);
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: hymns.length,
              itemBuilder: (BuildContext _, int i) =>
                  HymnCard(hymn: hymns[i]),
            );
          },
        ),
      ),
    );
  }
}
