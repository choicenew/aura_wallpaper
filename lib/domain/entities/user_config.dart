import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_config.freezed.dart';
part 'user_config.g.dart';

@freezed
// 必须添加 'abstract' 关键字，因为 UserConfig._() 使得此类成为了基�?
// 而混入的 _$UserConfig 包含未实现的抽象 getter
abstract class UserConfig with _$UserConfig {
  const UserConfig._();

  const factory UserConfig({
    String? shadowId,
    @Default('other') String gender, // 'male', 'female', 'other'
    @Default(25) int age,
    @Default(false) bool enableTherapy,
    @Default(false) bool enableEcoMode,
    @Default(true) bool enableWeather,
    @Default(false) bool enableDND,
    String? wallpaperAlignment,
    @Default(60) int refreshIntervalMinutes,
    @Default('system') String themeMode, // 'light', 'dark', 'system'
    @Default('immersive') String layoutMode, // 'immersive', 'waterfall'
    @Default('warm') String themeColor, // 'warm' (amber), 'cool' (cyan)
    @Default(false) bool enableAutoChangeHome,
    @Default(false) bool enableAutoChangeLock,
    @Default([]) List<String> homeCollectionIds,
    @Default([]) List<String> lockCollectionIds,
    @Default(true) bool backupCollections,
    @Default(true) bool backupDownloads,
    @Default([]) List<String> backupCollectionIds,
    @Default('collections') String homeWallpaperSource,
    @Default('collections') String lockWallpaperSource,
    @Default(true) bool separateHomeLock,
    @Default(4) int preloadCount, // 预加载数�?
  }) = _UserConfig;

  factory UserConfig.fromJson(Map<String, dynamic> json) =>
      _$UserConfigFromJson(json);
}
