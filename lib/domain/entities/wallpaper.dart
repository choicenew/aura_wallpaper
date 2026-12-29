import 'package:pyro_media_models/pyro_media_models.dart' show MediaEntity;
import 'package:pyro_wallpaper_models/pyro_wallpaper_models.dart'
    show WallpaperContentRating, WallpaperContentType, WallpaperEntity;

export 'package:pyro_media_models/pyro_media_models.dart' show MediaEntity;
export 'package:pyro_wallpaper_models/pyro_wallpaper_models.dart'
    show WallpaperContentRating, WallpaperContentType, WallpaperEntity;

/// JSON/Map serialization helpers for the immutable `pyro_wallpaper_models.WallpaperEntity`.
extension WallpaperEntityJsonExt on WallpaperEntity {
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'originUrl': originUrl,
      'pageCount': pageCount,
      'contentRating': contentRating?.name,
      'contentType': contentType?.name,
      'viewsCount': viewsCount,
      'likesCount': likesCount,
      'metadata': metadata,
      'httpHeaders': httpHeaders,
      'url': url,
      'timestamp': timestamp.toIso8601String(),
      'sourceName': sourceName,
      'sourceId': sourceId,
      'author': author,
      'authorAvatar': authorAvatar,
      'authorUrl': authorUrl,
      'isFavorite': isFavorite,
      'tags': tags,
      'primaryColor': primaryColor,
      'brightness': brightness,
      'width': width,
      'height': height,
      'isBlacklisted': isBlacklisted,
      'localPath': localPath,
      'viewDuration': viewDuration,
    };
  }
}

/// Deserializer helper for creating [WallpaperEntity] from JSON or plugin maps.
abstract final class WallpaperEntityCodec {
  static WallpaperEntity fromJson(Map<String, dynamic> json) => fromMap(json);

  static WallpaperEntity fromMap(Map<String, dynamic> map) {
    final rawRating = map['contentRating'] ?? map['rating'];
    WallpaperContentRating? rating;
    if (rawRating is String) {
      for (final r in WallpaperContentRating.values) {
        if (r.name == rawRating) {
          rating = r;
          break;
        }
      }
    }

    final rawType = map['contentType'] ?? map['type'];
    WallpaperContentType? contentType;
    if (rawType is String) {
      for (final t in WallpaperContentType.values) {
        if (t.name == rawType) {
          contentType = t;
          break;
        }
      }
    }

    DateTime ts = DateTime.now();
    final rawTs = map['timestamp'];
    if (rawTs is String) {
      ts = DateTime.tryParse(rawTs) ?? ts;
    } else if (rawTs is int) {
      ts = DateTime.fromMillisecondsSinceEpoch(rawTs);
    }

    final rawHeaders = map['httpHeaders'];
    Map<String, String>? headers;
    if (rawHeaders is Map) {
      headers = rawHeaders.map((k, v) => MapEntry(k.toString(), v.toString()));
    }

    final rawTags = map['tags'];
    List<String>? tags;
    if (rawTags is List) {
      tags = rawTags.map((e) => e.toString()).toList();
    }

    final rawAuthor = map['author'];
    final String? authorName = rawAuthor is Map
        ? rawAuthor['name']?.toString()
        : rawAuthor?.toString();
    final String? authorAvatar = map['authorAvatar']?.toString() ??
        (rawAuthor is Map ? rawAuthor['avatar']?.toString() : null);
    final String? authorUrl = map['authorUrl']?.toString() ??
        (rawAuthor is Map ? rawAuthor['homeUrl']?.toString() : null);

    return WallpaperEntity(
      id: map['id']?.toString(),
      title: map['title']?.toString(),
      description: map['description']?.toString(),
      originUrl: map['originUrl']?.toString(),
      pageCount: map['pageCount'] is num ? (map['pageCount'] as num).toInt() : null,
      contentRating: rating,
      contentType: contentType,
      viewsCount: map['viewsCount'] is num
          ? (map['viewsCount'] as num).toInt()
          : (map['views_count'] is num ? (map['views_count'] as num).toInt() : null),
      likesCount: map['likesCount'] is num
          ? (map['likesCount'] as num).toInt()
          : (map['likes_count'] is num ? (map['likes_count'] as num).toInt() : null),
      metadata: map['metadata'] is Map
          ? Map<String, dynamic>.from(map['metadata'] as Map)
          : null,
      httpHeaders: headers,
      url: (map['url'] ?? map['contentUrl'] ?? map['coverUrl'] ?? '').toString(),
      timestamp: ts,
      sourceName: (map['sourceName'] ?? map['source'] ?? 'unknown').toString(),
      sourceId: (map['sourceId'] ?? 'unknown').toString(),
      author: authorName,
      authorAvatar: authorAvatar,
      authorUrl: authorUrl,
      isFavorite: map['isFavorite'] == true,
      tags: tags,
      primaryColor: map['primaryColor']?.toString(),
      brightness:
          map['brightness'] is num ? (map['brightness'] as num).toDouble() : null,
      width: map['width'] is num ? (map['width'] as num).toInt() : null,
      height: map['height'] is num ? (map['height'] as num).toInt() : null,
      isBlacklisted: map['isBlacklisted'] == true,
      localPath: map['localPath']?.toString(),
      viewDuration:
          map['viewDuration'] is num ? (map['viewDuration'] as num).toInt() : 0,
    );
  }
}
