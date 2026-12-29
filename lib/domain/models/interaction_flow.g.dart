// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interaction_flow.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InteractionFlow _$InteractionFlowFromJson(Map<String, dynamic> json) =>
    _InteractionFlow(
      flowId: json['flowId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sourceWallpaperId: json['sourceWallpaperId'] as String,
      sourceProviderId: json['sourceProviderId'] as String,
      sourceTags: (json['sourceTags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      sourceAuthorName: json['sourceAuthorName'] as String?,
      intent: $enumDecode(_$InteractionIntentEnumMap, json['intent']),
      targetAuthorName: json['targetAuthorName'] as String?,
      targetEntityId: json['targetEntityId'] as String?,
      isFollowedAuthor: json['isFollowedAuthor'] as bool? ?? false,
      isDownloaded: json['isDownloaded'] as bool? ?? false,
      viewDurationMillis: (json['viewDurationMillis'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$InteractionFlowToJson(_InteractionFlow instance) =>
    <String, dynamic>{
      'flowId': instance.flowId,
      'timestamp': instance.timestamp.toIso8601String(),
      'sourceWallpaperId': instance.sourceWallpaperId,
      'sourceProviderId': instance.sourceProviderId,
      'sourceTags': instance.sourceTags,
      'sourceAuthorName': instance.sourceAuthorName,
      'intent': _$InteractionIntentEnumMap[instance.intent]!,
      'targetAuthorName': instance.targetAuthorName,
      'targetEntityId': instance.targetEntityId,
      'isFollowedAuthor': instance.isFollowedAuthor,
      'isDownloaded': instance.isDownloaded,
      'viewDurationMillis': instance.viewDurationMillis,
    };

const _$InteractionIntentEnumMap = {
  InteractionIntent.viewDetail: 'viewDetail',
  InteractionIntent.inspect: 'inspect',
  InteractionIntent.openAuthor: 'openAuthor',
  InteractionIntent.save: 'save',
  InteractionIntent.setWallpaper: 'setWallpaper',
  InteractionIntent.share: 'share',
  InteractionIntent.collect: 'collect',
  InteractionIntent.like: 'like',
};
