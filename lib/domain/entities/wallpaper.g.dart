// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallpaper.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WallpaperEntity _$WallpaperEntityFromJson(Map<String, dynamic> json) =>
    WallpaperEntity(
      id: json['id'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      originUrl: json['originUrl'] as String?,
      pageCount: (json['pageCount'] as num?)?.toInt(),
      contentRating: json['contentRating'] as String?,
      contentType: json['contentType'] as String?,
      viewsCount: (json['viewsCount'] as num?)?.toInt(),
      likesCount: (json['likesCount'] as num?)?.toInt(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      httpHeaders: (json['httpHeaders'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      url: json['url'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sourceName: json['sourceName'] as String,
      sourceId: json['sourceId'] as String? ?? 'unknown',
      author: json['author'] as String?,
      authorAvatar: json['authorAvatar'] as String?,
      authorUrl: json['authorUrl'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      primaryColor: json['primaryColor'] as String?,
      brightness: (json['brightness'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      isBlacklisted: json['isBlacklisted'] as bool? ?? false,
      localPath: json['localPath'] as String?,
      viewDuration: (json['viewDuration'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$WallpaperEntityToJson(WallpaperEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'originUrl': instance.originUrl,
      'pageCount': instance.pageCount,
      'contentRating': instance.contentRating,
      'contentType': instance.contentType,
      'viewsCount': instance.viewsCount,
      'likesCount': instance.likesCount,
      'metadata': instance.metadata,
      'httpHeaders': instance.httpHeaders,
      'url': instance.url,
      'timestamp': instance.timestamp.toIso8601String(),
      'sourceName': instance.sourceName,
      'sourceId': instance.sourceId,
      'author': instance.author,
      'authorAvatar': instance.authorAvatar,
      'authorUrl': instance.authorUrl,
      'isFavorite': instance.isFavorite,
      'tags': instance.tags,
      'primaryColor': instance.primaryColor,
      'brightness': instance.brightness,
      'width': instance.width,
      'height': instance.height,
      'isBlacklisted': instance.isBlacklisted,
      'localPath': instance.localPath,
      'viewDuration': instance.viewDuration,
    };
