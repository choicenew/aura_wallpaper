import 'package:pyro_media_models/pyro_media_models.dart' as media;
import 'package:pyro_wallpaper_models/pyro_wallpaper_models.dart' as pyro;

import '../../domain/entities/collection.dart';
import '../../domain/entities/followed_author.dart';
import '../../domain/entities/plugin.dart';
import '../../domain/entities/wallpaper.dart';

/// Bidirectional adapter/mapper helpers bridging `aura_wallpaper` domain entities
/// to `pyro_wallpaper_models` and `pyro_media_models`.
class PyroEntityMapper {
  const PyroEntityMapper._();

  // ---------------------------------------------------------------------------
  // Enum helpers
  // ---------------------------------------------------------------------------

  static pyro.WallpaperContentType? parseContentType(String? raw) {
    if (raw == null) return null;
    for (final value in pyro.WallpaperContentType.values) {
      if (value.name == raw.toLowerCase()) return value;
    }
    return null;
  }

  static pyro.WallpaperContentRating? parseContentRating(String? raw) {
    if (raw == null) return null;
    for (final value in pyro.WallpaperContentRating.values) {
      if (value.name == raw.toLowerCase()) return value;
    }
    return null;
  }

  static media.ContentRating toMediaContentRating(String? raw) {
    if (raw == null) return media.ContentRating.everyone;
    for (final value in media.ContentRating.values) {
      if (value.name == raw.toLowerCase()) return value;
    }
    return media.ContentRating.everyone;
  }

  static pyro.WallpaperSourceProtocol inferSourceProtocol(PluginEntity plugin) {
    final normalizedType = plugin.type.toLowerCase();
    if (normalizedType.contains('local')) {
      return pyro.WallpaperSourceProtocol.local;
    }
    if (plugin.configJson != null && plugin.configJson!.isNotEmpty) {
      return pyro.WallpaperSourceProtocol.declarativeExtractor;
    }
    return pyro.WallpaperSourceProtocol.network;
  }

  // ---------------------------------------------------------------------------
  // WallpaperEntity (local <-> pyro_wallpaper_models <-> pyro_media_models)
  // ---------------------------------------------------------------------------

  static pyro.WallpaperEntity toPyroWallpaper(WallpaperEntity entity) {
    return pyro.WallpaperEntity(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      originUrl: entity.originUrl,
      pageCount: entity.pageCount,
      contentRating: parseContentRating(entity.contentRating),
      contentType: parseContentType(entity.contentType),
      viewsCount: entity.viewsCount,
      likesCount: entity.likesCount,
      metadata: entity.metadata,
      httpHeaders: entity.httpHeaders,
      url: entity.url,
      timestamp: entity.timestamp,
      sourceName: entity.sourceName,
      sourceId: entity.sourceId,
      author: entity.author,
      authorAvatar: entity.authorAvatar,
      authorUrl: entity.authorUrl,
      isFavorite: entity.isFavorite,
      tags: entity.tags,
      primaryColor: entity.primaryColor,
      brightness: entity.brightness,
      width: entity.width,
      height: entity.height,
      isBlacklisted: entity.isBlacklisted,
      localPath: entity.localPath,
      viewDuration: entity.viewDuration,
    );
  }

  static WallpaperEntity fromPyroWallpaper(pyro.WallpaperEntity entity) {
    return WallpaperEntity(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      originUrl: entity.originUrl,
      pageCount: entity.pageCount,
      contentRating: entity.contentRating?.name,
      contentType: entity.contentType?.name,
      viewsCount: entity.viewsCount,
      likesCount: entity.likesCount,
      metadata: entity.metadata,
      httpHeaders: entity.httpHeaders,
      url: entity.url,
      timestamp: entity.timestamp,
      sourceName: entity.sourceName,
      sourceId: entity.sourceId,
      author: entity.author,
      authorAvatar: entity.authorAvatar,
      authorUrl: entity.authorUrl,
      isFavorite: entity.isFavorite,
      tags: entity.tags,
      primaryColor: entity.primaryColor,
      brightness: entity.brightness,
      width: entity.width,
      height: entity.height,
      isBlacklisted: entity.isBlacklisted,
      localPath: entity.localPath,
      viewDuration: entity.viewDuration,
    );
  }

  static media.MediaEntity toMediaEntity(WallpaperEntity entity) {
    final resolution = (entity.width != null && entity.height != null)
        ? '${entity.width}x${entity.height}'
        : null;
    final creators = <String, String>{
      if (entity.author != null && entity.author!.isNotEmpty)
        'author': entity.author!,
    };
    final customMetadata = <String, dynamic>{
      ...?entity.metadata,
      'sourceName': entity.sourceName,
      if (entity.originUrl != null) 'originUrl': entity.originUrl,
      if (entity.authorAvatar != null) 'authorAvatar': entity.authorAvatar,
      if (entity.authorUrl != null) 'authorUrl': entity.authorUrl,
      if (entity.primaryColor != null) 'primaryColor': entity.primaryColor,
      if (entity.brightness != null) 'brightness': entity.brightness,
      if (entity.viewsCount != null) 'viewsCount': entity.viewsCount,
      if (entity.likesCount != null) 'likesCount': entity.likesCount,
      'isBlacklisted': entity.isBlacklisted,
      'viewDuration': entity.viewDuration,
      if (entity.contentType != null)
        'wallpaperContentType': entity.contentType,
    };

    return media.MediaEntity(
      id: entity.id ?? entity.url,
      title: entity.title ?? '',
      coverUrl: entity.url,
      description: entity.description,
      type: media.MediaType.wallpaper,
      sourceId: entity.sourceId,
      contentUrl: entity.originUrl ?? entity.url,
      localPath: entity.localPath,
      creators: creators,
      resolution: resolution,
      pageCount: entity.pageCount,
      rating: toMediaContentRating(entity.contentRating),
      tags: entity.tags ?? const [],
      createTime: entity.timestamp,
      httpHeaders: entity.httpHeaders ?? const {},
      customMetadata: customMetadata,
      isFavorite: entity.isFavorite,
      isDownloaded: entity.localPath != null && entity.localPath!.isNotEmpty,
    );
  }

  // ---------------------------------------------------------------------------
  // CollectionEntity (local <-> pyro_wallpaper_models)
  // ---------------------------------------------------------------------------

  static pyro.CollectionEntity toPyroCollection(CollectionEntity entity) {
    return pyro.CollectionEntity(
      id: entity.id,
      name: entity.name,
      createdAt: entity.createdAt,
      coverUrl: entity.coverUrl,
      wallpaperUrls: entity.wallpaperUrls,
    );
  }

  static CollectionEntity fromPyroCollection(
    pyro.CollectionEntity entity, {
    bool isAutoChangeSource = false,
  }) {
    return CollectionEntity(
      id: entity.id,
      name: entity.name,
      createdAt: entity.createdAt,
      coverUrl: entity.coverUrl,
      wallpaperUrls: entity.wallpaperUrls,
      isAutoChangeSource: isAutoChangeSource,
    );
  }

  // ---------------------------------------------------------------------------
  // PluginEntity <-> WallpaperSourceEntity
  // ---------------------------------------------------------------------------

  static pyro.WallpaperSourceEntity toWallpaperSource(PluginEntity entity) {
    return pyro.WallpaperSourceEntity(
      id: entity.identifier,
      name: entity.name,
      url: entity.path,
      icon: entity.icon,
      group: entity.type,
      protocol: inferSourceProtocol(entity),
      isEnabled: entity.isEnabled,
      rawDefinition: entity.configJson ?? '',
      metadata: <String, dynamic>{
        'version': entity.version,
        if (entity.description != null) 'description': entity.description,
        'priority': entity.priority,
        if (entity.maxPreload != null) 'maxPreload': entity.maxPreload,
        if (entity.supportedLanguages != null)
          'supportedLanguages': entity.supportedLanguages,
        if (entity.defaultLanguage != null)
          'defaultLanguage': entity.defaultLanguage,
      },
    );
  }

  // ---------------------------------------------------------------------------
  // FollowedAuthor (Isar) <-> FollowedAuthorEntity
  // ---------------------------------------------------------------------------

  static pyro.FollowedAuthorEntity toPyroFollowedAuthor(FollowedAuthor author) {
    return pyro.FollowedAuthorEntity(
      authorName: author.authorName,
      sourceId: author.sourceId,
      profileImageUrl: author.profileImageUrl,
      profileUrl: author.profileUrl,
      followedAt: author.followedAt,
      sampleImages: author.sampleImages,
    );
  }

  static FollowedAuthor fromPyroFollowedAuthor(
    pyro.FollowedAuthorEntity entity,
  ) {
    return FollowedAuthor()
      ..authorName = entity.authorName
      ..sourceId = entity.sourceId
      ..profileImageUrl = entity.profileImageUrl
      ..profileUrl = entity.profileUrl
      ..followedAt = entity.followedAt
      ..sampleImages = entity.sampleImages;
  }
}
