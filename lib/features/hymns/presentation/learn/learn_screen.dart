import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/history_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/hymn.dart';
import '../detail/hymn_detail_controller.dart';

/// Learn option: plays the admin's educational videos with speed control,
/// position saving and resume. Only admin-provided videos are shown.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key, required this.hymnId});

  final String hymnId;

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  VideoPlayerController? _controller;
  int _selectedIndex = 0;
  double _speed = 1;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFirstVideo());
  }

  Future<void> _openFirstVideo() async {
    final HymnDetailState detail =
        ref.read(hymnDetailControllerProvider(widget.hymnId));
    Hymn? hymn = detail.hymn;
    if (hymn == null) {
      await ref.read(hymnDetailControllerProvider(widget.hymnId).notifier).load();
      hymn = ref.read(hymnDetailControllerProvider(widget.hymnId)).hymn;
    }
    final List<MediaAsset> videos = hymn?.videoAssets ?? <MediaAsset>[];
    if (videos.isEmpty) return;
    await _openVideo(videos, 0);
  }

  Future<void> _openVideo(List<MediaAsset> videos, int index) async {
    final MediaAsset video = videos[index];
    _selectedIndex = index;
    await _controller?.dispose();
    final VideoPlayerController controller =
        VideoPlayerController.networkUrl(Uri.parse(video.url));
    _controller = controller;

    await controller.initialize();
    final HistoryRepository history = ref.read(historyRepositoryProvider);
    final int? saved = await history.getPosition(
        hymnId: widget.hymnId, mediaId: video.id, kind: 'watch');
    if (saved != null && saved > 0) {
      await controller.seekTo(Duration(seconds: saved));
    }
    await controller.setPlaybackSpeed(_speed);
    await controller.play();

    controller.addListener(() {
      if (_isSaving) return;
      _isSaving = true;
      final VideoPlayerController c = controller;
      // Save watch position every ~5 seconds of playback.
      Future<void>.delayed(const Duration(seconds: 5), () {
        _isSaving = false;
        if (!c.value.isInitialized) return;
        if (!c.value.isPlaying) return;
        ref.read(historyRepositoryProvider).savePosition(
              hymnId: widget.hymnId,
              mediaId: video.id,
              kind: 'watch',
              positionSeconds: c.value.position.inSeconds,
              durationSeconds: c.value.duration.inSeconds,
            );
      });
      if (mounted) setState(() {});
    });

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    final HymnDetailState detail =
        ref.watch(hymnDetailControllerProvider(widget.hymnId));
    final Hymn? hymn = detail.hymn;
    final List<MediaAsset> videos = hymn?.videoAssets ?? <MediaAsset>[];

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.learn)),
        body: videos.isEmpty
            ? EmptyState(message: l10n.emptySearch)
            : Column(
                children: <Widget>[
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _controller?.value.isInitialized ?? false
                        ? Stack(
                            alignment: Alignment.bottomCenter,
                            children: <Widget>[
                              VideoPlayer(_controller!),
                              _Controls(controller: _controller!),
                            ],
                          )
                        : Container(
                            color: Colors.black,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white)),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        Text(
                          '${l10n.playbackSpeed}: ',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(width: 8),
                        SegmentedButton<double>(
                          segments: const <ButtonSegment<double>>[
                            ButtonSegment<double>(
                                value: 0.75, label: Text('0.75x')),
                            ButtonSegment<double>(value: 1, label: Text('1x')),
                            ButtonSegment<double>(
                                value: 1.5, label: Text('1.5x')),
                            ButtonSegment<double>(value: 2, label: Text('2x')),
                          ],
                          selected: <double>{_speed},
                          onSelectionChanged: (Set<double> s) async {
                            setState(() => _speed = s.first);
                            await _controller?.setPlaybackSpeed(_speed);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: videos.length,
                      itemBuilder: (BuildContext _, int i) => ListTile(
                        selected: i == _selectedIndex,
                        leading: Icon(
                          i == _selectedIndex
                              ? Icons.play_circle_rounded
                              : Icons.smart_display_outlined,
                          color: AppColors.burgundy,
                        ),
                        title: Text(
                          videos[i].title ??
                              '${l10n.learn} ${i + 1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _openVideo(videos, i),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black45,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: AppColors.deepRed,
              bufferedColor: Colors.white38,
              backgroundColor: Colors.white24,
            ),
          ),
          Row(
            children: <Widget>[
              IconButton(
                color: Colors.white,
                icon: Icon(controller.value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded),
                onPressed: () => controller.value.isPlaying
                    ? controller.pause()
                    : controller.play(),
              ),
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: controller,
                builder: (BuildContext _, VideoPlayerValue v, Widget? __) =>
                    Text(
                  '${v.position.mmss} / ${v.duration.hhmmss}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const Spacer(),
              IconButton(
                color: Colors.white,
                icon: Icon(controller.value.volume == 0
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded),
                onPressed: () => controller.setVolume(
                    controller.value.volume == 0 ? 1 : 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
