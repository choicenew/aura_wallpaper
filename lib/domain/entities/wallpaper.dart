import 'package:json_annotation/json_annotation.dart';

part 'wallpaper.g.dart';

@JsonSerializable()
class WallpaperEntity {
  final String? id;
  final String? title;
  final String? description;
  final String? originUrl;
  final int? pageCount;
  final String? contentRating;

  // [NEW] Ultimate Generic Fields
  final String? contentType; // 'image', 'video', 'manga', 'gif'
  final int? viewsCount;
  final int? likesCount;
  final Map<String, dynamic>?
      metadata; // Catch-all for site-specific extras (e.g. AI-info, Camera)
  final Map<String, String>? httpHeaders; // Critical for Referer/Cookie (Pixiv)

  final String url;
  final DateTime timestamp;
  final String sourceName;
  final String sourceId;
  final String? author;
  final String? authorAvatar;
  final String? authorUrl;
  bool isFavorite;
  List<String>? tags;
  String? primaryColor;
  double? brightness;
  int? width;
  int? height;
  bool isBlacklisted;
  String? localPath;
  int viewDuration;

  WallpaperEntity({
    this.id,
    this.title,
    this.description,
    this.originUrl,
    this.pageCount,
    this.contentRating,
    this.contentType, // [NEW]
    this.viewsCount, // [NEW]
    this.likesCount, // [NEW]
    this.metadata, // [NEW]
    this.httpHeaders, // [NEW]
    required this.url,
    required this.timestamp,
    required this.sourceName,
    this.sourceId = 'unknown',
    this.author,
    this.authorAvatar,
    this.authorUrl,
    this.isFavorite = false,
    this.tags,
    this.primaryColor,
    this.brightness,
    this.width,
    this.height,
    this.isBlacklisted = false,
    this.localPath,
    this.viewDuration = 0,
  });

  factory WallpaperEntity.fromJson(Map<String, dynamic> json) =>
      _$WallpaperEntityFromJson(json);

  Map<String, dynamic> toJson() => _$WallpaperEntityToJson(this);

  factory WallpaperEntity.fromMap(Map<String, dynamic> map) =>
      _$WallpaperEntityFromJson(map);

  WallpaperEntity copyWith({
    String? id, // [NEW]
    String? title,
    String? url,
    DateTime? timestamp,
    String? sourceName,
    String? sourceId,
    String? author,
    String? authorAvatar,
    String? authorUrl,
    bool? isFavorite,
    List<String>? tags,
    String? primaryColor,
    double? brightness,
    int? width,
    int? height,
    bool? isBlacklisted,
    String? localPath,
    int? viewDuration,
  }) {
    return WallpaperEntity(
      id: id ?? this.id, // [NEW]
      title: title ?? this.title,
      url: url ?? this.url,
      timestamp: timestamp ?? this.timestamp,
      sourceName: sourceName ?? this.sourceName,
      sourceId: sourceId ?? this.sourceId,
      author: author ?? this.author,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      authorUrl: authorUrl ?? this.authorUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      primaryColor: primaryColor ?? this.primaryColor,
      brightness: brightness ?? this.brightness,
      width: width ?? this.width,
      height: height ?? this.height,
      isBlacklisted: isBlacklisted ?? this.isBlacklisted,
      localPath: localPath ?? this.localPath,
      viewDuration: viewDuration ?? this.viewDuration,
    );
  }
}
