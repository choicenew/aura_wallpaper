// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserConfig _$UserConfigFromJson(Map<String, dynamic> json) => _UserConfig(
      shadowId: json['shadowId'] as String?,
      gender: json['gender'] as String? ?? 'other',
      age: (json['age'] as num?)?.toInt() ?? 25,
      enableTherapy: json['enableTherapy'] as bool? ?? false,
      enableEcoMode: json['enableEcoMode'] as bool? ?? false,
      enableWeather: json['enableWeather'] as bool? ?? true,
      enableDND: json['enableDND'] as bool? ?? false,
      wallpaperAlignment: json['wallpaperAlignment'] as String?,
      refreshIntervalMinutes:
          (json['refreshIntervalMinutes'] as num?)?.toInt() ?? 60,
      themeMode: json['themeMode'] as String? ?? 'system',
      layoutMode: json['layoutMode'] as String? ?? 'immersive',
      themeColor: json['themeColor'] as String? ?? 'warm',
      enableAutoChangeHome: json['enableAutoChangeHome'] as bool? ?? false,
      enableAutoChangeLock: json['enableAutoChangeLock'] as bool? ?? false,
      homeCollectionIds: (json['homeCollectionIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      lockCollectionIds: (json['lockCollectionIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      backupCollections: json['backupCollections'] as bool? ?? true,
      backupDownloads: json['backupDownloads'] as bool? ?? true,
      backupCollectionIds: (json['backupCollectionIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      homeWallpaperSource:
          json['homeWallpaperSource'] as String? ?? 'collections',
      lockWallpaperSource:
          json['lockWallpaperSource'] as String? ?? 'collections',
      separateHomeLock: json['separateHomeLock'] as bool? ?? true,
      preloadCount: (json['preloadCount'] as num?)?.toInt() ?? 4,
    );

Map<String, dynamic> _$UserConfigToJson(_UserConfig instance) =>
    <String, dynamic>{
      'shadowId': instance.shadowId,
      'gender': instance.gender,
      'age': instance.age,
      'enableTherapy': instance.enableTherapy,
      'enableEcoMode': instance.enableEcoMode,
      'enableWeather': instance.enableWeather,
      'enableDND': instance.enableDND,
      'wallpaperAlignment': instance.wallpaperAlignment,
      'refreshIntervalMinutes': instance.refreshIntervalMinutes,
      'themeMode': instance.themeMode,
      'layoutMode': instance.layoutMode,
      'themeColor': instance.themeColor,
      'enableAutoChangeHome': instance.enableAutoChangeHome,
      'enableAutoChangeLock': instance.enableAutoChangeLock,
      'homeCollectionIds': instance.homeCollectionIds,
      'lockCollectionIds': instance.lockCollectionIds,
      'backupCollections': instance.backupCollections,
      'backupDownloads': instance.backupDownloads,
      'backupCollectionIds': instance.backupCollectionIds,
      'homeWallpaperSource': instance.homeWallpaperSource,
      'lockWallpaperSource': instance.lockWallpaperSource,
      'separateHomeLock': instance.separateHomeLock,
      'preloadCount': instance.preloadCount,
    };
