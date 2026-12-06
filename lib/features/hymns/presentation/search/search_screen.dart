import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/hymn.dart';
import 'search_controller.dart';

/// Fast hymn search with Arabic normalization and live results.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(searchControllerProvider.notifier)
            .search(widget.initialQuery);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    final SearchState state = ref.watch(searchControllerProvider);

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.initialQuery.isEmpty,
                onChanged: ref
                    .read(searchControllerProvider.notifier)
                    .onQueryChanged,
                onSubmitted: ref
                    .read(searchControllerProvider.notifier)
                    .search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: state.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            ref
                                .read(searchControllerProvider.notifier)
                                .search('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            if (state.isSearching)
              const LinearProgressIndicator(minHeight: 2),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.errorGeneric),
              )
            else if (state.searched && state.results.isEmpty)
              Expanded(child: EmptyState(message: l10n.emptySearch))
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.results.length,
                  itemBuilder: (BuildContext _, int i) =>
                      _HymnListTile(hymn: state.results[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HymnListTile extends StatelessWidget {
  const _HymnListTile({required this.hymn});

  final Hymn hymn;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => context.go('/hymn/${hymn.id}'),
        leading: const Icon(Icons.music_note_rounded,
            color: AppColors.burgundy),
        title: Text(
          hymn.title(isArabic: l10n.isArabic),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hymn.description(isArabic: l10n.isArabic) == null
            ? null
            : Text(
                hymn.description(isArabic: l10n.isArabic)!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
