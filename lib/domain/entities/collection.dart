import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'collection.g.dart';

@JsonSerializable()
class CollectionEntity extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;
  final String? coverUrl;
  final List<String> wallpaperUrls;
  final bool isAutoChangeSource;

  const CollectionEntity({
    required this.id,
    required this.name,
    required this.createdAt,
    this.coverUrl,
    this.wallpaperUrls = const [],
    this.isAutoChangeSource = false,
  });

  factory CollectionEntity.fromJson(Map<String, dynamic> json) =>
      _$CollectionEntityFromJson(json);

  Map<String, dynamic> toJson() => _$CollectionEntityToJson(this);

  CollectionEntity copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    String? coverUrl,
    List<String>? wallpaperUrls,
    bool? isAutoChangeSource,
  }) {
    return CollectionEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      coverUrl: coverUrl ?? this.coverUrl,
      wallpaperUrls: wallpaperUrls ?? this.wallpaperUrls,
      isAutoChangeSource: isAutoChangeSource ?? this.isAutoChangeSource,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, createdAt, coverUrl, wallpaperUrls, isAutoChangeSource];
}
