/// Human-readable formatting helpers.
extension DurationFormatting on Duration {
  String get mmss {
    final int m = inMinutes.remainder(60);
    final int s = inSeconds.remainder(60);
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get hhmmss {
    if (inHours > 0) {
      final int m = inMinutes.remainder(60);
      final int s = inSeconds.remainder(60);
      return '$inHours:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return mmss;
  }
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final double kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final double mb = kb / 1024;
  if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
  return '${(mb / 1024).toStringAsFixed(2)} GB';
}
