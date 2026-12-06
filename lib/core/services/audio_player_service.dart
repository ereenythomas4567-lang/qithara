import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../features/hymns/domain/entities/hymn.dart';
import 'download_manager.dart';

/// Audio playback for the Listen option. Supports the original files
/// uploaded by the admin, background playback, lock-screen controls,
/// speed control, next/previous playlists and local (downloaded) files.
class AudioPlayerService {
  AudioPlayerService(this._ref) {
    _player.playbackEventStream.listen((PlaybackEvent _) {}, onError: (Object e, StackTrace st) {
      _lastError = e;
    });
  }

  final Ref _ref;
  final AudioPlayer _player = AudioPlayer();
  Object? _lastError;

  AudioPlayer get player => _player;

  /// Loads [assets] as an offline-aware playlist and starts at [initialIndex].
  /// Downloaded files play from disk; the rest stream from the admin's URL.
  Future<void> loadPlaylist(
    List<MediaAsset> assets, {
    int initialIndex = 0,
    required String hymnTitle,
    String? artworkUrl,
  }) async {
    final DownloadManager downloads = _ref.read(downloadManagerProvider);
    final List<AudioSource> sources = <AudioSource>[];

    for (final MediaAsset asset in assets) {
      final String? local = await downloads.localPathFor(asset.id);
      final MediaItem tag = MediaItem(
        id: asset.id,
        title: asset.title ?? hymnTitle,
        album: hymnTitle,
        artUri: artworkUrl != null ? Uri.tryParse(artworkUrl) : null,
      );
      sources.add(
        local != null
            ? AudioSource.uri(Uri.file(local), tag: tag)
            : AudioSource.uri(Uri.parse(asset.url), tag: tag),
      );
    }

    if (sources.isEmpty) return;
    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: initialIndex,
    );
  }

  Future<void> play() => _player.play();

  Future<void> pause() => _player.pause();

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> seekToIndex(int index) =>
      _player.seek(Duration.zero, index: index);

  Future<void> setSpeed(double speed) =>
      _player.setSpeed(speed);

  Future<void> next() async {
    final bool hasNext = _player.hasNext;
    if (hasNext) await _player.seekToNext();
  }

  Future<void> previous() async {
    final bool hasPrevious = _player.hasPrevious;
    if (hasPrevious) await _player.seekToPrevious();
  }

  /// Whether the last failure was a local-file problem (missing download).
  bool get hasError => _lastError != null;

  bool get isPlaying => _player.playing;

  Future<void> dispose() => _player.dispose();
}

final Provider<AudioPlayerService> audioPlayerServiceProvider =
    Provider<AudioPlayerService>((ref) => AudioPlayerService(ref));
