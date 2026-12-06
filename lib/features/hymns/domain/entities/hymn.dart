/// Domain entities. Pure Dart, no Flutter or JSON dependencies.
class Category {
  const Category({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.icon,
    this.sortOrder = 0,
  });

  final String id;
  final String nameAr;
  final String? nameEn;
  final String? icon;
  final int sortOrder;

  String displayName({required bool isArabic}) =>
      isArabic ? nameAr : (nameEn ?? nameAr);
}

enum MediaType { audio, video, hazzatImage, document }

enum HazzatDocumentKind { image, pdf, text }

class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.hymnId,
    required this.type,
    required this.url,
    this.title,
    this.mimeType,
    this.sizeBytes,
    this.pageNumber,
    this.sortOrder = 0,
  });

  final String id;
  final String hymnId;
  final MediaType type;
  final String url;
  final String? title;
  final String? mimeType;
  final int? sizeBytes;
  final int? pageNumber;
  final int sortOrder;
}

class Hymn {
  const Hymn({
    required this.id,
    required this.titleAr,
    this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.categoryId,
    this.thumbnailUrl,
    this.imageUrl,
    this.featured = false,
    this.assets = const <MediaAsset>[],
  });

  final String id;
  final String titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String categoryId;
  final String? thumbnailUrl;
  final String? imageUrl;
  final bool featured;
  final List<MediaAsset> assets;

  String title({required bool isArabic}) =>
      isArabic ? titleAr : (titleEn ?? titleAr);

  String? description({required bool isArabic}) =>
      isArabic ? descriptionAr : (descriptionEn ?? descriptionAr);

  List<MediaAsset> get audioAssets => assets
      .where((MediaAsset a) => a.type == MediaType.audio)
      .toList()
    ..sort((MediaAsset a, MediaAsset b) => a.sortOrder.compareTo(b.sortOrder));

  List<MediaAsset> get videoAssets => assets
      .where((MediaAsset a) => a.type == MediaType.video)
      .toList()
    ..sort((MediaAsset a, MediaAsset b) => a.sortOrder.compareTo(b.sortOrder));

  List<MediaAsset> get hazzatImages => assets
      .where(
          (MediaAsset a) => a.type == MediaType.hazzatImage)
      .toList()
    ..sort((MediaAsset a, MediaAsset b) =>
        (a.pageNumber ?? a.sortOrder).compareTo(b.pageNumber ?? b.sortOrder));

  List<MediaAsset> get documents => assets
      .where((MediaAsset a) =>
          a.type == MediaType.document &&
          (a.mimeType?.contains('pdf') ?? a.url.toLowerCase().endsWith('.pdf')))
      .toList();
}

class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;
}
