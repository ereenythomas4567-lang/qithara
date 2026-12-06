import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/localization/app_strings.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/hymns/domain/entities/hymn.dart';

/// Card for a hymn in horizontal carousels and lists.
class HymnCard extends ConsumerWidget {
  const HymnCard({super.key, required this.hymn, this.width = 150});

  final Hymn hymn;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: () => context.go('/hymn/${hymn.id}'),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _Thumbnail(url: hymn.thumbnailUrl ?? hymn.imageUrl),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  hymn.title(isArabic: l10n.isArabic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Container(
        color: AppColors.softBeige,
        child: const Icon(Icons.music_note_rounded,
            size: 40, color: AppColors.burgundy),
      );
    }
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      httpHeaders: const <String, String>{},
      placeholder: (BuildContext c, String _) =>
          Container(color: AppColors.softBeige),
      errorWidget: (BuildContext c, String _, dynamic __) => Container(
        color: AppColors.softBeige,
        child: const Icon(Icons.music_note_rounded,
            size: 40, color: AppColors.burgundy),
      ),
    );
  }
}

/// Section header with optional "view all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onMore});

  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.burgundy,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (onMore != null)
            TextButton(
              onPressed: onMore,
              child: Text(l10n.viewAll),
            ),
        ],
      ),
    );
  }
}

/// Friendly empty state used across screens.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.queue_music_rounded,
    this.action,
  });

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            if (action != null) ...<Widget>[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// Live offline indicator, rendered at scaffold level by ConnectivityBanner.
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key, required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: online ? 0 : 34,
      color: online ? Colors.transparent : AppColors.burgundy,
      child: online
          ? const SizedBox.shrink()
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.wifi_off_rounded,
                    size: 16, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  l10n.connectionOffline,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
    );
  }
}

/// Global connectivity listener: shows the offline bar and triggers
/// a content refresh when the network returns (sync mechanism).
class ConnectivityBanner extends ConsumerStatefulWidget {
  const ConnectivityBanner({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends ConsumerState<ConnectivityBanner> {
  bool _online = true;
  bool _wasOffline = false;

  @override
  void initState() {
    super.initState();
    final ConnectivityService service =
        ref.read(connectivityServiceProvider);
    _online = service.isOnline;
    service.onStatusChange.listen(_onStatus);
  }

  Future<void> _onStatus(bool online) async {
    if (!mounted) return;
    setState(() => _online = online);
    if (online && _wasOffline) {
      _wasOffline = false;
      await ref.read(hymnRepositoryProvider).refresh();
    } else if (!online) {
      _wasOffline = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        OfflineBar(online: _online),
        Expanded(child: widget.child),
      ],
    );
  }
}
