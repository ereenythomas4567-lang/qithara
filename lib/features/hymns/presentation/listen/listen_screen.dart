import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/audio_player_service.dart';
import '../../../../core/services/download_manager.dart';
import '../../../../core/services/history_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/hymn.dart';
import '../detail/hymn_detail_controller.dart';

/// Professional audio player for the admin's original recordings:
/// play/pause, seek, duration, speed, next/previous, background playback,
/// lock-screen controls (via just_audio_background) and offline downloads.
class ListenScreen extends ConsumerStatefulWidget {
  const ListenScreen({super.key, required this.hymnId});

  final String hymnId;

  @override
  ConsumerState<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends ConsumerState<ListenScreen> {
  StreamSubscription<Duration>? _positionSub;
  Timer? _saveTimer;
  int _currentAssetIndex = 0;
  double _speed = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setup());
  }

  Future<void> _setup() async {
    final HymnDetailState detail =
        ref.read(hymnDetailControllerProvider(widget.hymnId));
    final Hymn? hymn = detail.hymn;
    if (hymn == null) {
      await ref.read(hymnDetailControllerProvider(widget.hymnId).notifier).load();
      return _setupRetry(0);
    }
    final List<MediaAsset> audio = hymn.audioAssets;
    if (audio.isEmpty) return;

    final HistoryRepository history = ref.read(historyRepositoryProvider);
    final int? savedPosition =
        await history.getPosition(hymnId: hymn.id, kind: 'listen');

    final AudioPlayerService service =
        ref.read(audioPlayerServiceProvider);
    await service.loadPlaylist(
      audio,
      hymnTitle: hymn.title(isArabic: true),
      artworkUrl: hymn.imageUrl,
    );

    _positionSub = service.player.positionStream.listen((Duration d) {
      if (!mounted) return;
      setState(() {});
      // Persist progress for "Continue learning" every 5 seconds.
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(seconds: 5), () {
        ref.read(historyRepositoryProvider).savePosition(
              hymnId: widget.hymnId,
              mediaId: audio[_currentAssetIndex].id,
              kind: 'listen',
              positionSeconds: d.inSeconds,
              durationSeconds: service.player.duration?.inSeconds,
            );
      });
    });

    if (savedPosition != null && savedPosition > 0) {
      await service.seek(Duration(seconds: savedPosition));
    }
    await service.play();
    if (mounted) setState(() {});
  }

  Future<void> _setupRetry(int attempt) async {
    if (attempt > 2) return;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final Hymn? hymn =
        ref.read(hymnDetailControllerProvider(widget.hymnId)).hymn;
    if (hymn == null) {
      return _setupRetry(attempt + 1);
    }
    return _setup();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _saveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    final HymnDetailState detail =
        ref.watch(hymnDetailControllerProvider(widget.hymnId));
    final Hymn? hymn = detail.hymn;
    final AudioPlayerService audio = ref.watch(audioPlayerServiceProvider);

    if (hymn == null || hymn.audioAssets.isEmpty) {
      return Directionality(
        textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(),
          body: EmptyState(message: l10n.emptySearch),
        ),
      );
    }

    final List<MediaAsset> tracks = hymn.audioAssets;
    final MediaAsset current = tracks[_currentAssetIndex];

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.listen)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              Text(
                current.title ?? hymn.title(isArabic: l10n.isArabic),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.nowPlaying,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              _CoverArt(url: hymn.imageUrl),
              const SizedBox(height: 24),
              StreamBuilder<Duration>(
                stream: audio.player.positionStream,
                builder: (BuildContext _, AsyncSnapshot<Duration> snap) {
                  final Duration position =
                      snap.data ?? Duration.zero;
                  final Duration total =
                      audio.player.duration ?? Duration.zero;
                  return Column(
                    children: <Widget>[
                      Slider(
                        value: total == Duration.zero
                            ? 0
                            : position.inMilliseconds
                                .clamp(0, total.inMilliseconds)
                                .toDouble(),
                        max: total == Duration.zero
                            ? 1
                            : total.inMilliseconds.toDouble(),
                        onChanged: total == Duration.zero
                            ? null
                            : (double v) =>
                                audio.seek(Duration(milliseconds: v.toInt())),
                      ),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(position.mmss),
                          Text(total.hhmmss),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded, size: 36),
                    onPressed: tracks.length > 1
                        ? () async {
                            await audio.previous();
                            setState(() {
                              _currentAssetIndex =
                                  (_currentAssetIndex - 1)
                                      .clamp(0, tracks.length - 1);
                            });
                          }
                        : null,
                  ),
                  const SizedBox(width: 8),
                  StreamBuilder<PlayerState>(
                    stream: audio.player.playerStateStream,
                    builder: (BuildContext _,
                        AsyncSnapshot<PlayerState> snap) {
                      final bool playing =
                          snap.data?.playing ?? false;
                      return Container(
                        decoration: const BoxDecoration(
                          color: AppColors.burgundy,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          iconSize: 40,
                          color: Colors.white,
                          icon: Icon(playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded),
                          onPressed: () =>
                              playing ? audio.pause() : audio.play(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, size: 36),
                    onPressed: tracks.length > 1
                        ? () async {
                            await audio.next();
                            setState(() {
                              _currentAssetIndex =
                                  (_currentAssetIndex + 1)
                                      .clamp(0, tracks.length - 1);
                            });
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<double>(
                segments: const <ButtonSegment<double>>[
                  ButtonSegment<double>(value: 0.75, label: Text('0.75x')),
                  ButtonSegment<double>(value: 1, label: Text('1x')),
                  ButtonSegment<double>(value: 1.5, label: Text('1.5x')),
                  ButtonSegment<double>(value: 2, label: Text('2x')),
                ],
                selected: <double>{_speed},
                onSelectionChanged: (Set<double> s) {
                  setState(() => _speed = s.first);
                  audio.setSpeed(s.first);
                },
              ),
              const SizedBox(height: 16),
              _DownloadButton(asset: current),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.6,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.softBeige,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: url != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                      const Icon(Icons.headphones_rounded,
                          size: 64, color: AppColors.burgundy),
                ),
              )
            : const Icon(Icons.headphones_rounded,
                size: 64, color: AppColors.burgundy),
      ),
    );
  }
}

class _DownloadButton extends ConsumerWidget {
  const _DownloadButton({required this.asset});

  final MediaAsset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final AsyncValue<bool> downloaded =
        ref.watch(mediaDownloadedProvider(asset.id));

    return downloaded.when(
      data: (bool isDownloaded) => FilledButton.tonalIcon(
        icon: Icon(isDownloaded
            ? Icons.download_done_rounded
            : Icons.download_rounded),
        label: Text(isDownloaded ? l10n.downloaded : l10n.download),
        onPressed: isDownloaded
            ? null
            : () async {
                await ref.read(downloadManagerProvider).enqueue(asset);
                ref.invalidate(mediaDownloadedProvider(asset.id));
              },
      ),
      loading: () => const SizedBox(
        height: 40,
        width: 40,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (Object _, StackTrace __) => Text(l10n.errorGeneric),
    );
  }
}
