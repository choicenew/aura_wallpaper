// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CollectionEntity _$CollectionEntityFromJson(Map<String, dynamic> json) =>
    CollectionEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      coverUrl: json['coverUrl'] as String?,
      wallpaperUrls: (json['wallpaperUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isAutoChangeSource: json['isAutoChangeSource'] as bool? ?? false,
    );

Map<String, dynamic> _$CollectionEntityToJson(CollectionEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
      'coverUrl': instance.coverUrl,
      'wallpaperUrls': instance.wallpaperUrls,
      'isAutoChangeSource': instance.isAutoChangeSource,
    };
