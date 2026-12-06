import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/download_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/hymn.dart';
import '../detail/hymn_detail_controller.dart';
import 'pdf_viewer_screen.dart';

/// Hazzat option: high-quality sheet images with zoom, full screen,
/// page navigation, download-for-offline, plus PDF viewing when provided.
/// Nothing is converted to text or musical notation — images render as-is.
class HazzatScreen extends ConsumerWidget {
  const HazzatScreen({super.key, required this.hymnId});

  final String hymnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final HymnDetailState detail =
        ref.watch(hymnDetailControllerProvider(hymnId));
    final Hymn? hymn = detail.hymn;
    final List<MediaAsset> pages = hymn?.hazzatImages ?? <MediaAsset>[];
    final List<MediaAsset> pdfs = hymn?.documents ?? <MediaAsset>[];

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.hazzat)),
        body: pages.isEmpty && pdfs.isEmpty
            ? EmptyState(message: l10n.emptySearch)
            : Column(
                children: <Widget>[
                  if (pdfs.isNotEmpty)
                    ...pdfs.map(
                      (MediaAsset pdf) => ListTile(
                        leading:
                            const Icon(Icons.picture_as_pdf_rounded,
                                color: AppColors.deepRed),
                        title: Text(pdf.title ?? 'PDF'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) =>
                                PdfViewerScreen(asset: pdf),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 160,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: pages.length,
                      itemBuilder: (BuildContext _, int i) => _PageThumb(
                        asset: pages[i],
                        onPageOpen: () => _openViewer(context, pages, i),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _openViewer(
      BuildContext context, List<MediaAsset> pages, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) =>
            HazzatViewer(pages: pages, initialIndex: initialIndex),
      ),
    );
  }
}

class _PageThumb extends ConsumerWidget {
  const _PageThumb({required this.asset, required this.onPageOpen});

  final MediaAsset asset;
  final VoidCallback onPageOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: InkWell(
        onTap: onPageOpen,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Image.network(
                asset.url,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                    const Icon(Icons.broken_image_rounded),
              ),
            ),
            _HazzatDownloadBar(asset: asset),
          ],
        ),
      ),
    );
  }
}

class _HazzatDownloadBar extends ConsumerWidget {
  const _HazzatDownloadBar({required this.asset});

  final MediaAsset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool> downloaded =
        ref.watch(mediaDownloadedProvider(asset.id));
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: downloaded.valueOrNull ?? false
          ? const Icon(Icons.download_done_rounded,
              color: AppColors.success)
          : const Icon(Icons.download_rounded),
      onPressed: (downloaded.valueOrNull ?? false)
          ? null
          : () async {
              await ref.read(downloadManagerProvider).enqueue(asset);
              ref.invalidate(mediaDownloadedProvider(asset.id));
            },
    );
  }
}

/// Full-screen zoomable viewer with page navigation and per-page download.
class HazzatViewer extends ConsumerStatefulWidget {
  const HazzatViewer({
    super.key,
    required this.pages,
    required this.initialIndex,
  });

  final List<MediaAsset> pages;
  final int initialIndex;

  @override
  ConsumerState<HazzatViewer> createState() => _HazzatViewerState();
}

class _HazzatViewerState extends ConsumerState<HazzatViewer> {
  late int _index = widget.initialIndex;
  late final PhotoViewController _photoController = PhotoViewController();

  @override
  void dispose() {
    _photoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    final MediaAsset page = widget.pages[_index];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_index + 1} / ${widget.pages.length}',
          style: const TextStyle(color: Colors.white),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.download_rounded, color: Colors.white),
            onPressed: () async {
              await ref.read(downloadManagerProvider).enqueue(page);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.downloading)),
                );
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          PhotoViewGallery.builder(
            itemCount: widget.pages.length,
            pageController: PageController(initialPage: _index),
            builder: (BuildContext _, int i) {
              final MediaAsset asset = widget.pages[i];
              return PhotoViewGalleryPageOptions(
                imageProvider: NetworkImage(asset.url),
                controller: _photoController,
                initialScale: PhotoViewComputedScale.contained * 0.95,
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 3,
                heroAttributes:
                    const PhotoViewHeroAttributes(tag: 'hazzat'),
              );
            },
            onPageChanged: (int i) => setState(() => _index = i),
            backgroundDecoration:
                const BoxDecoration(color: Colors.black),
          ),
          if (widget.pages.length > 1)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      IconButton(
                        color: Colors.white,
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: _index == 0
                            ? null
                            : () => setState(() => _index--),
                      ),
                      IconButton(
                        color: Colors.white,
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: _index == widget.pages.length - 1
                            ? null
                            : () => setState(() => _index++),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
