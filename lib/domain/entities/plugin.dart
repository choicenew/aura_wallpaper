import 'dart:convert';
import 'package:json_annotation/json_annotation.dart';

part 'plugin.g.dart';

@JsonSerializable()
class PluginEntity {
  final String identifier;
  final String name;
  final String type; // "Source", "Strategy", "Filter"
  final String path;
  bool isEnabled;
  final String version;
  String? description;
  String? configJson;
  final int priority;
  final int? maxPreload; // [NEW] Optional override for preload limit
  final String? icon; // [NEW]
  final List<String>? supportedLanguages; // [NEW V2]
  final String? defaultLanguage; // [NEW V2]

  PluginEntity({
    required this.identifier,
    required this.name,
    required this.type,
    required this.path,
    required this.isEnabled,
    required this.version,
    this.description,
    this.configJson,
    this.priority = 0,
    this.maxPreload,
    this.icon, // [NEW]
    this.supportedLanguages = const ['en'],
    this.defaultLanguage = 'en',
  });

  String get id => identifier;

  factory PluginEntity.fromJson(Map<String, dynamic> json) =>
      _$PluginEntityFromJson(json);

  Map<String, dynamic> toJson() => _$PluginEntityToJson(this);

  PluginEntity copyWith({
    String? identifier,
    String? name,
    String? type,
    String? path,
    bool? isEnabled,
    String? version,
    String? description,
    String? configJson,
    int? priority,
    int? maxPreload,
    String? icon, // [NEW]
    List<String>? supportedLanguages,
    String? defaultLanguage,
  }) {
    return PluginEntity(
      identifier: identifier ?? this.identifier,
      name: name ?? this.name,
      type: type ?? this.type,
      path: path ?? this.path,
      isEnabled: isEnabled ?? this.isEnabled,
      version: version ?? this.version,
      description: description ?? this.description,
      configJson: configJson ?? this.configJson,
      priority: priority ?? this.priority,
      maxPreload: maxPreload ?? this.maxPreload,
      icon: icon ?? this.icon,
      supportedLanguages: supportedLanguages ?? this.supportedLanguages,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
    );
  }

  Map<String, dynamic>? get config {
    if (configJson == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(configJson!));
    } catch (_) {
      return null;
    }
  }
}
