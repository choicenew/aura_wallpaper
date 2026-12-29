// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserConfig {
  String? get shadowId;
  String get gender;
  int get age;
  bool get enableTherapy;
  bool get enableEcoMode;
  bool get enableWeather;
  bool get enableDND;
  String? get wallpaperAlignment;
  int get refreshIntervalMinutes;
  String get themeMode;
  String get layoutMode;
  String get themeColor;
  bool get enableAutoChangeHome;
  bool get enableAutoChangeLock;
  List<String> get homeCollectionIds;
  List<String> get lockCollectionIds;
  bool get backupCollections;
  bool get backupDownloads;
  List<String> get backupCollectionIds;
  String get homeWallpaperSource;
  String get lockWallpaperSource;
  bool get separateHomeLock;
  int get preloadCount;

  /// Create a copy of UserConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserConfigCopyWith<UserConfig> get copyWith =>
      _$UserConfigCopyWithImpl<UserConfig>(this as UserConfig, _$identity);

  /// Serializes this UserConfig to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UserConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserConfig &&
            (identical(other.shadowId, _this.shadowId) ||
                other.shadowId == _this.shadowId) &&
            (identical(other.gender, _this.gender) ||
                other.gender == _this.gender) &&
            (identical(other.age, _this.age) || other.age == _this.age) &&
            (identical(other.enableTherapy, _this.enableTherapy) ||
                other.enableTherapy == _this.enableTherapy) &&
            (identical(other.enableEcoMode, _this.enableEcoMode) ||
                other.enableEcoMode == _this.enableEcoMode) &&
            (identical(other.enableWeather, _this.enableWeather) ||
                other.enableWeather == _this.enableWeather) &&
            (identical(other.enableDND, _this.enableDND) ||
                other.enableDND == _this.enableDND) &&
            (identical(other.wallpaperAlignment, _this.wallpaperAlignment) ||
                other.wallpaperAlignment == _this.wallpaperAlignment) &&
            (identical(other.refreshIntervalMinutes,
                    _this.refreshIntervalMinutes) ||
                other.refreshIntervalMinutes == _this.refreshIntervalMinutes) &&
            (identical(other.themeMode, _this.themeMode) ||
                other.themeMode == _this.themeMode) &&
            (identical(other.layoutMode, _this.layoutMode) ||
                other.layoutMode == _this.layoutMode) &&
            (identical(other.themeColor, _this.themeColor) ||
                other.themeColor == _this.themeColor) &&
            (identical(
                    other.enableAutoChangeHome, _this.enableAutoChangeHome) ||
                other.enableAutoChangeHome == _this.enableAutoChangeHome) &&
            (identical(
                    other.enableAutoChangeLock, _this.enableAutoChangeLock) ||
                other.enableAutoChangeLock == _this.enableAutoChangeLock) &&
            const DeepCollectionEquality()
                .equals(other.homeCollectionIds, _this.homeCollectionIds) &&
            const DeepCollectionEquality()
                .equals(other.lockCollectionIds, _this.lockCollectionIds) &&
            (identical(other.backupCollections, _this.backupCollections) ||
                other.backupCollections == _this.backupCollections) &&
            (identical(other.backupDownloads, _this.backupDownloads) ||
                other.backupDownloads == _this.backupDownloads) &&
            const DeepCollectionEquality()
                .equals(other.backupCollectionIds, _this.backupCollectionIds) &&
            (identical(other.homeWallpaperSource, _this.homeWallpaperSource) ||
                other.homeWallpaperSource == _this.homeWallpaperSource) &&
            (identical(other.lockWallpaperSource, _this.lockWallpaperSource) ||
                other.lockWallpaperSource == _this.lockWallpaperSource) &&
            (identical(other.separateHomeLock, _this.separateHomeLock) ||
                other.separateHomeLock == _this.separateHomeLock) &&
            (identical(other.preloadCount, _this.preloadCount) ||
                other.preloadCount == _this.preloadCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UserConfig;
    return Object.hashAll([
      runtimeType,
      _this.shadowId,
      _this.gender,
      _this.age,
      _this.enableTherapy,
      _this.enableEcoMode,
      _this.enableWeather,
      _this.enableDND,
      _this.wallpaperAlignment,
      _this.refreshIntervalMinutes,
      _this.themeMode,
      _this.layoutMode,
      _this.themeColor,
      _this.enableAutoChangeHome,
      _this.enableAutoChangeLock,
      const DeepCollectionEquality().hash(_this.homeCollectionIds),
      const DeepCollectionEquality().hash(_this.lockCollectionIds),
      _this.backupCollections,
      _this.backupDownloads,
      const DeepCollectionEquality().hash(_this.backupCollectionIds),
      _this.homeWallpaperSource,
      _this.lockWallpaperSource,
      _this.separateHomeLock,
      _this.preloadCount
    ]);
  }

  @override
  String toString() {
    final _this = this as UserConfig;
    return 'UserConfig(shadowId: ${_this.shadowId}, gender: ${_this.gender}, age: ${_this.age}, enableTherapy: ${_this.enableTherapy}, enableEcoMode: ${_this.enableEcoMode}, enableWeather: ${_this.enableWeather}, enableDND: ${_this.enableDND}, wallpaperAlignment: ${_this.wallpaperAlignment}, refreshIntervalMinutes: ${_this.refreshIntervalMinutes}, themeMode: ${_this.themeMode}, layoutMode: ${_this.layoutMode}, themeColor: ${_this.themeColor}, enableAutoChangeHome: ${_this.enableAutoChangeHome}, enableAutoChangeLock: ${_this.enableAutoChangeLock}, homeCollectionIds: ${_this.homeCollectionIds}, lockCollectionIds: ${_this.lockCollectionIds}, backupCollections: ${_this.backupCollections}, backupDownloads: ${_this.backupDownloads}, backupCollectionIds: ${_this.backupCollectionIds}, homeWallpaperSource: ${_this.homeWallpaperSource}, lockWallpaperSource: ${_this.lockWallpaperSource}, separateHomeLock: ${_this.separateHomeLock}, preloadCount: ${_this.preloadCount})';
  }
}

/// @nodoc
abstract mixin class $UserConfigCopyWith<$Res> {
  factory $UserConfigCopyWith(
          UserConfig value, $Res Function(UserConfig) _then) =
      _$UserConfigCopyWithImpl;
  @useResult
  $Res call(
      {String? shadowId,
      String gender,
      int age,
      bool enableTherapy,
      bool enableEcoMode,
      bool enableWeather,
      bool enableDND,
      String? wallpaperAlignment,
      int refreshIntervalMinutes,
      String themeMode,
      String layoutMode,
      String themeColor,
      bool enableAutoChangeHome,
      bool enableAutoChangeLock,
      List<String> homeCollectionIds,
      List<String> lockCollectionIds,
      bool backupCollections,
      bool backupDownloads,
      List<String> backupCollectionIds,
      String homeWallpaperSource,
      String lockWallpaperSource,
      bool separateHomeLock,
      int preloadCount});
}

/// @nodoc
class _$UserConfigCopyWithImpl<$Res> implements $UserConfigCopyWith<$Res> {
  _$UserConfigCopyWithImpl(this._self, this._then);

  final UserConfig _self;
  final $Res Function(UserConfig) _then;

  /// Create a copy of UserConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? shadowId = freezed,
    Object? gender = null,
    Object? age = null,
    Object? enableTherapy = null,
    Object? enableEcoMode = null,
    Object? enableWeather = null,
    Object? enableDND = null,
    Object? wallpaperAlignment = freezed,
    Object? refreshIntervalMinutes = null,
    Object? themeMode = null,
    Object? layoutMode = null,
    Object? themeColor = null,
    Object? enableAutoChangeHome = null,
    Object? enableAutoChangeLock = null,
    Object? homeCollectionIds = null,
    Object? lockCollectionIds = null,
    Object? backupCollections = null,
    Object? backupDownloads = null,
    Object? backupCollectionIds = null,
    Object? homeWallpaperSource = null,
    Object? lockWallpaperSource = null,
    Object? separateHomeLock = null,
    Object? preloadCount = null,
  }) {
    return _then(UserConfig(
      shadowId: freezed == shadowId
          ? _self.shadowId
          : shadowId // ignore: cast_nullable_to_non_nullable
              as String?,
      gender: null == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String,
      age: null == age
          ? _self.age
          : age // ignore: cast_nullable_to_non_nullable
              as int,
      enableTherapy: null == enableTherapy
          ? _self.enableTherapy
          : enableTherapy // ignore: cast_nullable_to_non_nullable
              as bool,
      enableEcoMode: null == enableEcoMode
          ? _self.enableEcoMode
          : enableEcoMode // ignore: cast_nullable_to_non_nullable
              as bool,
      enableWeather: null == enableWeather
          ? _self.enableWeather
          : enableWeather // ignore: cast_nullable_to_non_nullable
              as bool,
      enableDND: null == enableDND
          ? _self.enableDND
          : enableDND // ignore: cast_nullable_to_non_nullable
              as bool,
      wallpaperAlignment: freezed == wallpaperAlignment
          ? _self.wallpaperAlignment
          : wallpaperAlignment // ignore: cast_nullable_to_non_nullable
              as String?,
      refreshIntervalMinutes: null == refreshIntervalMinutes
          ? _self.refreshIntervalMinutes
          : refreshIntervalMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      themeMode: null == themeMode
          ? _self.themeMode
          : themeMode // ignore: cast_nullable_to_non_nullable
              as String,
      layoutMode: null == layoutMode
          ? _self.layoutMode
          : layoutMode // ignore: cast_nullable_to_non_nullable
              as String,
      themeColor: null == themeColor
          ? _self.themeColor
          : themeColor // ignore: cast_nullable_to_non_nullable
              as String,
      enableAutoChangeHome: null == enableAutoChangeHome
          ? _self.enableAutoChangeHome
          : enableAutoChangeHome // ignore: cast_nullable_to_non_nullable
              as bool,
      enableAutoChangeLock: null == enableAutoChangeLock
          ? _self.enableAutoChangeLock
          : enableAutoChangeLock // ignore: cast_nullable_to_non_nullable
              as bool,
      homeCollectionIds: null == homeCollectionIds
          ? _self.homeCollectionIds
          : homeCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lockCollectionIds: null == lockCollectionIds
          ? _self.lockCollectionIds
          : lockCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      backupCollections: null == backupCollections
          ? _self.backupCollections
          : backupCollections // ignore: cast_nullable_to_non_nullable
              as bool,
      backupDownloads: null == backupDownloads
          ? _self.backupDownloads
          : backupDownloads // ignore: cast_nullable_to_non_nullable
              as bool,
      backupCollectionIds: null == backupCollectionIds
          ? _self.backupCollectionIds
          : backupCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      homeWallpaperSource: null == homeWallpaperSource
          ? _self.homeWallpaperSource
          : homeWallpaperSource // ignore: cast_nullable_to_non_nullable
              as String,
      lockWallpaperSource: null == lockWallpaperSource
          ? _self.lockWallpaperSource
          : lockWallpaperSource // ignore: cast_nullable_to_non_nullable
              as String,
      separateHomeLock: null == separateHomeLock
          ? _self.separateHomeLock
          : separateHomeLock // ignore: cast_nullable_to_non_nullable
              as bool,
      preloadCount: null == preloadCount
          ? _self.preloadCount
          : preloadCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserConfig].
extension UserConfigPatterns on UserConfig {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_UserConfig value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserConfig() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_UserConfig value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserConfig():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_UserConfig value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserConfig() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String? shadowId,
            String gender,
            int age,
            bool enableTherapy,
            bool enableEcoMode,
            bool enableWeather,
            bool enableDND,
            String? wallpaperAlignment,
            int refreshIntervalMinutes,
            String themeMode,
            String layoutMode,
            String themeColor,
            bool enableAutoChangeHome,
            bool enableAutoChangeLock,
            List<String> homeCollectionIds,
            List<String> lockCollectionIds,
            bool backupCollections,
            bool backupDownloads,
            List<String> backupCollectionIds,
            String homeWallpaperSource,
            String lockWallpaperSource,
            bool separateHomeLock,
            int preloadCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserConfig() when $default != null:
        return $default(
            _that.shadowId,
            _that.gender,
            _that.age,
            _that.enableTherapy,
            _that.enableEcoMode,
            _that.enableWeather,
            _that.enableDND,
            _that.wallpaperAlignment,
            _that.refreshIntervalMinutes,
            _that.themeMode,
            _that.layoutMode,
            _that.themeColor,
            _that.enableAutoChangeHome,
            _that.enableAutoChangeLock,
            _that.homeCollectionIds,
            _that.lockCollectionIds,
            _that.backupCollections,
            _that.backupDownloads,
            _that.backupCollectionIds,
            _that.homeWallpaperSource,
            _that.lockWallpaperSource,
            _that.separateHomeLock,
            _that.preloadCount);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String? shadowId,
            String gender,
            int age,
            bool enableTherapy,
            bool enableEcoMode,
            bool enableWeather,
            bool enableDND,
            String? wallpaperAlignment,
            int refreshIntervalMinutes,
            String themeMode,
            String layoutMode,
            String themeColor,
            bool enableAutoChangeHome,
            bool enableAutoChangeLock,
            List<String> homeCollectionIds,
            List<String> lockCollectionIds,
            bool backupCollections,
            bool backupDownloads,
            List<String> backupCollectionIds,
            String homeWallpaperSource,
            String lockWallpaperSource,
            bool separateHomeLock,
            int preloadCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserConfig():
        return $default(
            _that.shadowId,
            _that.gender,
            _that.age,
            _that.enableTherapy,
            _that.enableEcoMode,
            _that.enableWeather,
            _that.enableDND,
            _that.wallpaperAlignment,
            _that.refreshIntervalMinutes,
            _that.themeMode,
            _that.layoutMode,
            _that.themeColor,
            _that.enableAutoChangeHome,
            _that.enableAutoChangeLock,
            _that.homeCollectionIds,
            _that.lockCollectionIds,
            _that.backupCollections,
            _that.backupDownloads,
            _that.backupCollectionIds,
            _that.homeWallpaperSource,
            _that.lockWallpaperSource,
            _that.separateHomeLock,
            _that.preloadCount);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String? shadowId,
            String gender,
            int age,
            bool enableTherapy,
            bool enableEcoMode,
            bool enableWeather,
            bool enableDND,
            String? wallpaperAlignment,
            int refreshIntervalMinutes,
            String themeMode,
            String layoutMode,
            String themeColor,
            bool enableAutoChangeHome,
            bool enableAutoChangeLock,
            List<String> homeCollectionIds,
            List<String> lockCollectionIds,
            bool backupCollections,
            bool backupDownloads,
            List<String> backupCollectionIds,
            String homeWallpaperSource,
            String lockWallpaperSource,
            bool separateHomeLock,
            int preloadCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserConfig() when $default != null:
        return $default(
            _that.shadowId,
            _that.gender,
            _that.age,
            _that.enableTherapy,
            _that.enableEcoMode,
            _that.enableWeather,
            _that.enableDND,
            _that.wallpaperAlignment,
            _that.refreshIntervalMinutes,
            _that.themeMode,
            _that.layoutMode,
            _that.themeColor,
            _that.enableAutoChangeHome,
            _that.enableAutoChangeLock,
            _that.homeCollectionIds,
            _that.lockCollectionIds,
            _that.backupCollections,
            _that.backupDownloads,
            _that.backupCollectionIds,
            _that.homeWallpaperSource,
            _that.lockWallpaperSource,
            _that.separateHomeLock,
            _that.preloadCount);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserConfig extends UserConfig {
  const _UserConfig(
      {this.shadowId,
      this.gender = 'other',
      this.age = 25,
      this.enableTherapy = false,
      this.enableEcoMode = false,
      this.enableWeather = true,
      this.enableDND = false,
      this.wallpaperAlignment,
      this.refreshIntervalMinutes = 60,
      this.themeMode = 'system',
      this.layoutMode = 'immersive',
      this.themeColor = 'warm',
      this.enableAutoChangeHome = false,
      this.enableAutoChangeLock = false,
      List<String> homeCollectionIds = const [],
      List<String> lockCollectionIds = const [],
      this.backupCollections = true,
      this.backupDownloads = true,
      List<String> backupCollectionIds = const [],
      this.homeWallpaperSource = 'collections',
      this.lockWallpaperSource = 'collections',
      this.separateHomeLock = true,
      this.preloadCount = 4})
      : _homeCollectionIds = homeCollectionIds,
        _lockCollectionIds = lockCollectionIds,
        _backupCollectionIds = backupCollectionIds,
        super._();
  factory _UserConfig.fromJson(Map<String, dynamic> json) =>
      _$UserConfigFromJson(json);

  @override
  final String? shadowId;
  @override
  @JsonKey()
  final String gender;
  @override
  @JsonKey()
  final int age;
  @override
  @JsonKey()
  final bool enableTherapy;
  @override
  @JsonKey()
  final bool enableEcoMode;
  @override
  @JsonKey()
  final bool enableWeather;
  @override
  @JsonKey()
  final bool enableDND;
  @override
  final String? wallpaperAlignment;
  @override
  @JsonKey()
  final int refreshIntervalMinutes;
  @override
  @JsonKey()
  final String themeMode;
  @override
  @JsonKey()
  final String layoutMode;
  @override
  @JsonKey()
  final String themeColor;
  @override
  @JsonKey()
  final bool enableAutoChangeHome;
  @override
  @JsonKey()
  final bool enableAutoChangeLock;
  final List<String> _homeCollectionIds;
  @override
  @JsonKey()
  List<String> get homeCollectionIds {
    if (_homeCollectionIds is EqualUnmodifiableListView)
      return _homeCollectionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_homeCollectionIds);
  }

  final List<String> _lockCollectionIds;
  @override
  @JsonKey()
  List<String> get lockCollectionIds {
    if (_lockCollectionIds is EqualUnmodifiableListView)
      return _lockCollectionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lockCollectionIds);
  }

  @override
  @JsonKey()
  final bool backupCollections;
  @override
  @JsonKey()
  final bool backupDownloads;
  final List<String> _backupCollectionIds;
  @override
  @JsonKey()
  List<String> get backupCollectionIds {
    if (_backupCollectionIds is EqualUnmodifiableListView)
      return _backupCollectionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_backupCollectionIds);
  }

  @override
  @JsonKey()
  final String homeWallpaperSource;
  @override
  @JsonKey()
  final String lockWallpaperSource;
  @override
  @JsonKey()
  final bool separateHomeLock;
  @override
  @JsonKey()
  final int preloadCount;

  /// Create a copy of UserConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserConfigCopyWith<_UserConfig> get copyWith =>
      __$UserConfigCopyWithImpl<_UserConfig>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserConfigToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserConfig &&
            (identical(other.shadowId, shadowId) ||
                other.shadowId == shadowId) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.enableTherapy, enableTherapy) ||
                other.enableTherapy == enableTherapy) &&
            (identical(other.enableEcoMode, enableEcoMode) ||
                other.enableEcoMode == enableEcoMode) &&
            (identical(other.enableWeather, enableWeather) ||
                other.enableWeather == enableWeather) &&
            (identical(other.enableDND, enableDND) ||
                other.enableDND == enableDND) &&
            (identical(other.wallpaperAlignment, wallpaperAlignment) ||
                other.wallpaperAlignment == wallpaperAlignment) &&
            (identical(other.refreshIntervalMinutes, refreshIntervalMinutes) ||
                other.refreshIntervalMinutes == refreshIntervalMinutes) &&
            (identical(other.themeMode, themeMode) ||
                other.themeMode == themeMode) &&
            (identical(other.layoutMode, layoutMode) ||
                other.layoutMode == layoutMode) &&
            (identical(other.themeColor, themeColor) ||
                other.themeColor == themeColor) &&
            (identical(other.enableAutoChangeHome, enableAutoChangeHome) ||
                other.enableAutoChangeHome == enableAutoChangeHome) &&
            (identical(other.enableAutoChangeLock, enableAutoChangeLock) ||
                other.enableAutoChangeLock == enableAutoChangeLock) &&
            const DeepCollectionEquality()
                .equals(other.homeCollectionIds, _homeCollectionIds) &&
            const DeepCollectionEquality()
                .equals(other.lockCollectionIds, _lockCollectionIds) &&
            (identical(other.backupCollections, backupCollections) ||
                other.backupCollections == backupCollections) &&
            (identical(other.backupDownloads, backupDownloads) ||
                other.backupDownloads == backupDownloads) &&
            const DeepCollectionEquality()
                .equals(other.backupCollectionIds, _backupCollectionIds) &&
            (identical(other.homeWallpaperSource, homeWallpaperSource) ||
                other.homeWallpaperSource == homeWallpaperSource) &&
            (identical(other.lockWallpaperSource, lockWallpaperSource) ||
                other.lockWallpaperSource == lockWallpaperSource) &&
            (identical(other.separateHomeLock, separateHomeLock) ||
                other.separateHomeLock == separateHomeLock) &&
            (identical(other.preloadCount, preloadCount) ||
                other.preloadCount == preloadCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      shadowId,
      gender,
      age,
      enableTherapy,
      enableEcoMode,
      enableWeather,
      enableDND,
      wallpaperAlignment,
      refreshIntervalMinutes,
      themeMode,
      layoutMode,
      themeColor,
      enableAutoChangeHome,
      enableAutoChangeLock,
      const DeepCollectionEquality().hash(_homeCollectionIds),
      const DeepCollectionEquality().hash(_lockCollectionIds),
      backupCollections,
      backupDownloads,
      const DeepCollectionEquality().hash(_backupCollectionIds),
      homeWallpaperSource,
      lockWallpaperSource,
      separateHomeLock,
      preloadCount
    ]);
  }

  @override
  String toString() {
    return 'UserConfig(shadowId: $shadowId, gender: $gender, age: $age, enableTherapy: $enableTherapy, enableEcoMode: $enableEcoMode, enableWeather: $enableWeather, enableDND: $enableDND, wallpaperAlignment: $wallpaperAlignment, refreshIntervalMinutes: $refreshIntervalMinutes, themeMode: $themeMode, layoutMode: $layoutMode, themeColor: $themeColor, enableAutoChangeHome: $enableAutoChangeHome, enableAutoChangeLock: $enableAutoChangeLock, homeCollectionIds: $homeCollectionIds, lockCollectionIds: $lockCollectionIds, backupCollections: $backupCollections, backupDownloads: $backupDownloads, backupCollectionIds: $backupCollectionIds, homeWallpaperSource: $homeWallpaperSource, lockWallpaperSource: $lockWallpaperSource, separateHomeLock: $separateHomeLock, preloadCount: $preloadCount)';
  }
}

/// @nodoc
abstract mixin class _$UserConfigCopyWith<$Res>
    implements $UserConfigCopyWith<$Res> {
  factory _$UserConfigCopyWith(
          _UserConfig value, $Res Function(_UserConfig) _then) =
      __$UserConfigCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String? shadowId,
      String gender,
      int age,
      bool enableTherapy,
      bool enableEcoMode,
      bool enableWeather,
      bool enableDND,
      String? wallpaperAlignment,
      int refreshIntervalMinutes,
      String themeMode,
      String layoutMode,
      String themeColor,
      bool enableAutoChangeHome,
      bool enableAutoChangeLock,
      List<String> homeCollectionIds,
      List<String> lockCollectionIds,
      bool backupCollections,
      bool backupDownloads,
      List<String> backupCollectionIds,
      String homeWallpaperSource,
      String lockWallpaperSource,
      bool separateHomeLock,
      int preloadCount});
}

/// @nodoc
class __$UserConfigCopyWithImpl<$Res> implements _$UserConfigCopyWith<$Res> {
  __$UserConfigCopyWithImpl(this._self, this._then);

  final _UserConfig _self;
  final $Res Function(_UserConfig) _then;

  /// Create a copy of UserConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? shadowId = freezed,
    Object? gender = null,
    Object? age = null,
    Object? enableTherapy = null,
    Object? enableEcoMode = null,
    Object? enableWeather = null,
    Object? enableDND = null,
    Object? wallpaperAlignment = freezed,
    Object? refreshIntervalMinutes = null,
    Object? themeMode = null,
    Object? layoutMode = null,
    Object? themeColor = null,
    Object? enableAutoChangeHome = null,
    Object? enableAutoChangeLock = null,
    Object? homeCollectionIds = null,
    Object? lockCollectionIds = null,
    Object? backupCollections = null,
    Object? backupDownloads = null,
    Object? backupCollectionIds = null,
    Object? homeWallpaperSource = null,
    Object? lockWallpaperSource = null,
    Object? separateHomeLock = null,
    Object? preloadCount = null,
  }) {
    return _then(_UserConfig(
      shadowId: freezed == shadowId
          ? _self.shadowId
          : shadowId // ignore: cast_nullable_to_non_nullable
              as String?,
      gender: null == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String,
      age: null == age
          ? _self.age
          : age // ignore: cast_nullable_to_non_nullable
              as int,
      enableTherapy: null == enableTherapy
          ? _self.enableTherapy
          : enableTherapy // ignore: cast_nullable_to_non_nullable
              as bool,
      enableEcoMode: null == enableEcoMode
          ? _self.enableEcoMode
          : enableEcoMode // ignore: cast_nullable_to_non_nullable
              as bool,
      enableWeather: null == enableWeather
          ? _self.enableWeather
          : enableWeather // ignore: cast_nullable_to_non_nullable
              as bool,
      enableDND: null == enableDND
          ? _self.enableDND
          : enableDND // ignore: cast_nullable_to_non_nullable
              as bool,
      wallpaperAlignment: freezed == wallpaperAlignment
          ? _self.wallpaperAlignment
          : wallpaperAlignment // ignore: cast_nullable_to_non_nullable
              as String?,
      refreshIntervalMinutes: null == refreshIntervalMinutes
          ? _self.refreshIntervalMinutes
          : refreshIntervalMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      themeMode: null == themeMode
          ? _self.themeMode
          : themeMode // ignore: cast_nullable_to_non_nullable
              as String,
      layoutMode: null == layoutMode
          ? _self.layoutMode
          : layoutMode // ignore: cast_nullable_to_non_nullable
              as String,
      themeColor: null == themeColor
          ? _self.themeColor
          : themeColor // ignore: cast_nullable_to_non_nullable
              as String,
      enableAutoChangeHome: null == enableAutoChangeHome
          ? _self.enableAutoChangeHome
          : enableAutoChangeHome // ignore: cast_nullable_to_non_nullable
              as bool,
      enableAutoChangeLock: null == enableAutoChangeLock
          ? _self.enableAutoChangeLock
          : enableAutoChangeLock // ignore: cast_nullable_to_non_nullable
              as bool,
      homeCollectionIds: null == homeCollectionIds
          ? _self._homeCollectionIds
          : homeCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      lockCollectionIds: null == lockCollectionIds
          ? _self._lockCollectionIds
          : lockCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      backupCollections: null == backupCollections
          ? _self.backupCollections
          : backupCollections // ignore: cast_nullable_to_non_nullable
              as bool,
      backupDownloads: null == backupDownloads
          ? _self.backupDownloads
          : backupDownloads // ignore: cast_nullable_to_non_nullable
              as bool,
      backupCollectionIds: null == backupCollectionIds
          ? _self._backupCollectionIds
          : backupCollectionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      homeWallpaperSource: null == homeWallpaperSource
          ? _self.homeWallpaperSource
          : homeWallpaperSource // ignore: cast_nullable_to_non_nullable
              as String,
      lockWallpaperSource: null == lockWallpaperSource
          ? _self.lockWallpaperSource
          : lockWallpaperSource // ignore: cast_nullable_to_non_nullable
              as String,
      separateHomeLock: null == separateHomeLock
          ? _self.separateHomeLock
          : separateHomeLock // ignore: cast_nullable_to_non_nullable
              as bool,
      preloadCount: null == preloadCount
          ? _self.preloadCount
          : preloadCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
