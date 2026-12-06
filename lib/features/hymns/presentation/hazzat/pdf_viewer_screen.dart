import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import '../../../../core/services/download_manager.dart';
import '../../domain/entities/hymn.dart';

/// Renders admin-provided PDF hazzat sheets. Only original files are shown.
class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, required this.asset});

  final MediaAsset asset;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  String? _localPath;
  bool _loading = true;
  String? _error;
  int _pages = 0;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    try {
      // Prefer the offline copy when one was downloaded already.
      final DownloadManager downloads = ref.read(downloadManagerProvider);
      String? path = await downloads.localPathFor(widget.asset.id);
      if (path == null) {
        await downloads.enqueue(widget.asset);
        path = await downloads.localPathFor(widget.asset.id);
      }
      if (!mounted) return;
      if (path == null) {
        setState(() {
          _loading = false;
          _error = 'pdf_unavailable';
        });
        return;
      }
      setState(() {
        _localPath = path;
        _loading = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'pdf_error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_localPath == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(_error ?? ''),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset.title ?? 'PDF'),
      ),
      body: PDFView(
        filePath: _localPath!,
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: true,
        pageFling: true,
        onRender: (int? pages) =>
            setState(() => _pages = pages ?? 0),
        onPageChanged: (int? page, int? total) =>
            setState(() => _currentPage = page ?? 0),
        onError: (dynamic error) =>
            setState(() => _error = error.toString()),
      ),
      bottomNavigationBar: _pages > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('$_currentPage / $_pages',
                    textAlign: TextAlign.center),
              ),
            )
          : null,
    );
  }
}
