// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PluginEntity _$PluginEntityFromJson(Map<String, dynamic> json) => PluginEntity(
      identifier: json['identifier'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      path: json['path'] as String,
      isEnabled: json['isEnabled'] as bool,
      version: json['version'] as String,
      description: json['description'] as String?,
      configJson: json['configJson'] as String?,
      priority: (json['priority'] as num?)?.toInt() ?? 0,
      maxPreload: (json['maxPreload'] as num?)?.toInt(),
      icon: json['icon'] as String?,
      supportedLanguages: (json['supportedLanguages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['en'],
      defaultLanguage: json['defaultLanguage'] as String? ?? 'en',
    );

Map<String, dynamic> _$PluginEntityToJson(PluginEntity instance) =>
    <String, dynamic>{
      'identifier': instance.identifier,
      'name': instance.name,
      'type': instance.type,
      'path': instance.path,
      'isEnabled': instance.isEnabled,
      'version': instance.version,
      'description': instance.description,
      'configJson': instance.configJson,
      'priority': instance.priority,
      'maxPreload': instance.maxPreload,
      'icon': instance.icon,
      'supportedLanguages': instance.supportedLanguages,
      'defaultLanguage': instance.defaultLanguage,
    };
