import '../../domain/entities/hymn.dart';

/// JSON contract with the QITHARA ADMIN PANEL backend (docs/API.md).
class CategoryModel {
  const CategoryModel._();

  static Category fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        nameAr: json['nameAr'] as String? ?? json['name_ar'] as String? ?? '',
        nameEn: json['nameEn'] as String?,
        icon: json['icon'] as String?,
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );

  static Map<String, dynamic> toDb(Category c) => <String, dynamic>{
        'id': c.id,
        'name_ar': c.nameAr,
        'name_en': c.nameEn,
        'icon': c.icon,
        'sort_order': c.sortOrder,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  static Category fromDb(Map<String, Object?> row) => Category(
        id: row['id'] as String,
        nameAr: row['name_ar'] as String? ?? '',
        nameEn: row['name_en'] as String?,
        icon: row['icon'] as String?,
        sortOrder: (row['sort_order'] as int?) ?? 0,
      );
}

class MediaAssetModel {
  const MediaAssetModel._();

  static MediaType _typeFromString(String raw) {
    switch (raw) {
      case 'audio':
        return MediaType.audio;
      case 'video':
        return MediaType.video;
      case 'hazzat_image':
        return MediaType.hazzatImage;
      case 'document':
        return MediaType.document;
      default:
        throw ArgumentError('Unknown media type: $raw');
    }
  }

  static String typeToString(MediaType type) {
    switch (type) {
      case MediaType.audio:
        return 'audio';
      case MediaType.video:
        return 'video';
      case MediaType.hazzatImage:
        return 'hazzat_image';
      case MediaType.document:
        return 'document';
    }
  }

  static MediaAsset fromJson(Map<String, dynamic> json) {
    final String type = json['type'] as String? ?? 'audio';
    return MediaAsset(
      id: json['id'] as String,
      hymnId: json['hymnId'] as String? ?? json['hymn_id'] as String? ?? '',
      type: _typeFromString(type),
      url: json['url'] as String,
      title: json['title'] as String?,
      mimeType: json['mimeType'] as String?,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
      pageNumber: (json['pageNumber'] as num?)?.toInt(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  static Map<String, dynamic> toDb(MediaAsset a) => <String, dynamic>{
        'id': a.id,
        'hymn_id': a.hymnId,
        'type': typeToString(a.type),
        'title': a.title,
        'url': a.url,
        'mime_type': a.mimeType,
        'size_bytes': a.sizeBytes,
        'page_number': a.pageNumber,
        'sort_order': a.sortOrder,
      };

  static MediaAsset fromDb(Map<String, Object?> row) => MediaAsset(
        id: row['id'] as String,
        hymnId: row['hymn_id'] as String,
        type: _typeFromString(row['type'] as String),
        url: row['url'] as String,
        title: row['title'] as String?,
        mimeType: row['mime_type'] as String?,
        sizeBytes: row['size_bytes'] as int?,
        pageNumber: row['page_number'] as int?,
        sortOrder: row['sort_order'] as int? ?? 0,
      );
}

class HymnModel {
  const HymnModel._();

  static Hymn fromJson(Map<String, dynamic> json) {
    final List<dynamic> assetsJson =
        (json['assets'] as List<dynamic>?) ?? const <dynamic>[];
    return Hymn(
      id: json['id'] as String,
      titleAr: json['titleAr'] as String? ?? json['title_ar'] as String? ?? '',
      titleEn: json['titleEn'] as String?,
      descriptionAr: json['descriptionAr'] as String?,
      descriptionEn: json['descriptionEn'] as String?,
      categoryId:
          json['categoryId'] as String? ?? json['category_id'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      featured: json['featured'] as bool? ?? false,
      assets: assetsJson
          .map((dynamic e) => MediaAssetModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Map<String, dynamic> toDb(Hymn h) => <String, dynamic>{
        'id': h.id,
        'title_ar': h.titleAr,
        'title_en': h.titleEn,
        'description_ar': h.descriptionAr,
        'description_en': h.descriptionEn,
        'category_id': h.categoryId,
        'thumbnail_url': h.thumbnailUrl,
        'image_url': h.imageUrl,
        'featured': h.featured ? 1 : 0,
        'status': 'published',
        'cached_at': DateTime.now().toUtc().toIso8601String(),
      };

  static Hymn fromDb(Map<String, Object?> row, {List<MediaAsset> assets = const []}) =>
      Hymn(
        id: row['id'] as String,
        titleAr: row['title_ar'] as String? ?? '',
        titleEn: row['title_en'] as String?,
        descriptionAr: row['description_ar'] as String?,
        descriptionEn: row['description_en'] as String?,
        categoryId: row['category_id'] as String? ?? '',
        thumbnailUrl: row['thumbnail_url'] as String?,
        imageUrl: row['image_url'] as String?,
        featured: (row['featured'] as int? ?? 0) == 1,
        assets: assets,
      );
}
