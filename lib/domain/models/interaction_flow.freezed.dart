// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interaction_flow.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InteractionFlow {
  String get flowId;
  DateTime get timestamp;
  String get sourceWallpaperId;
  String get sourceProviderId;
  List<String> get sourceTags;
  String? get sourceAuthorName;
  InteractionIntent get intent;
  String? get targetAuthorName;
  String? get targetEntityId;
  bool get isFollowedAuthor;
  bool get isDownloaded;
  int get viewDurationMillis;

  /// Create a copy of InteractionFlow
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InteractionFlowCopyWith<InteractionFlow> get copyWith =>
      _$InteractionFlowCopyWithImpl<InteractionFlow>(
          this as InteractionFlow, _$identity);

  /// Serializes this InteractionFlow to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as InteractionFlow;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InteractionFlow &&
            (identical(other.flowId, _this.flowId) ||
                other.flowId == _this.flowId) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.sourceWallpaperId, _this.sourceWallpaperId) ||
                other.sourceWallpaperId == _this.sourceWallpaperId) &&
            (identical(other.sourceProviderId, _this.sourceProviderId) ||
                other.sourceProviderId == _this.sourceProviderId) &&
            const DeepCollectionEquality()
                .equals(other.sourceTags, _this.sourceTags) &&
            (identical(other.sourceAuthorName, _this.sourceAuthorName) ||
                other.sourceAuthorName == _this.sourceAuthorName) &&
            (identical(other.intent, _this.intent) ||
                other.intent == _this.intent) &&
            (identical(other.targetAuthorName, _this.targetAuthorName) ||
                other.targetAuthorName == _this.targetAuthorName) &&
            (identical(other.targetEntityId, _this.targetEntityId) ||
                other.targetEntityId == _this.targetEntityId) &&
            (identical(other.isFollowedAuthor, _this.isFollowedAuthor) ||
                other.isFollowedAuthor == _this.isFollowedAuthor) &&
            (identical(other.isDownloaded, _this.isDownloaded) ||
                other.isDownloaded == _this.isDownloaded) &&
            (identical(other.viewDurationMillis, _this.viewDurationMillis) ||
                other.viewDurationMillis == _this.viewDurationMillis));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as InteractionFlow;
    return Object.hash(
        runtimeType,
        _this.flowId,
        _this.timestamp,
        _this.sourceWallpaperId,
        _this.sourceProviderId,
        const DeepCollectionEquality().hash(_this.sourceTags),
        _this.sourceAuthorName,
        _this.intent,
        _this.targetAuthorName,
        _this.targetEntityId,
        _this.isFollowedAuthor,
        _this.isDownloaded,
        _this.viewDurationMillis);
  }

  @override
  String toString() {
    final _this = this as InteractionFlow;
    return 'InteractionFlow(flowId: ${_this.flowId}, timestamp: ${_this.timestamp}, sourceWallpaperId: ${_this.sourceWallpaperId}, sourceProviderId: ${_this.sourceProviderId}, sourceTags: ${_this.sourceTags}, sourceAuthorName: ${_this.sourceAuthorName}, intent: ${_this.intent}, targetAuthorName: ${_this.targetAuthorName}, targetEntityId: ${_this.targetEntityId}, isFollowedAuthor: ${_this.isFollowedAuthor}, isDownloaded: ${_this.isDownloaded}, viewDurationMillis: ${_this.viewDurationMillis})';
  }
}

/// @nodoc
abstract mixin class $InteractionFlowCopyWith<$Res> {
  factory $InteractionFlowCopyWith(
          InteractionFlow value, $Res Function(InteractionFlow) _then) =
      _$InteractionFlowCopyWithImpl;
  @useResult
  $Res call(
      {String flowId,
      DateTime timestamp,
      String sourceWallpaperId,
      String sourceProviderId,
      List<String> sourceTags,
      String? sourceAuthorName,
      InteractionIntent intent,
      String? targetAuthorName,
      String? targetEntityId,
      bool isFollowedAuthor,
      bool isDownloaded,
      int viewDurationMillis});
}

/// @nodoc
class _$InteractionFlowCopyWithImpl<$Res>
    implements $InteractionFlowCopyWith<$Res> {
  _$InteractionFlowCopyWithImpl(this._self, this._then);

  final InteractionFlow _self;
  final $Res Function(InteractionFlow) _then;

  /// Create a copy of InteractionFlow
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? flowId = null,
    Object? timestamp = null,
    Object? sourceWallpaperId = null,
    Object? sourceProviderId = null,
    Object? sourceTags = null,
    Object? sourceAuthorName = freezed,
    Object? intent = null,
    Object? targetAuthorName = freezed,
    Object? targetEntityId = freezed,
    Object? isFollowedAuthor = null,
    Object? isDownloaded = null,
    Object? viewDurationMillis = null,
  }) {
    return _then(InteractionFlow(
      flowId: null == flowId
          ? _self.flowId
          : flowId // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sourceWallpaperId: null == sourceWallpaperId
          ? _self.sourceWallpaperId
          : sourceWallpaperId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceProviderId: null == sourceProviderId
          ? _self.sourceProviderId
          : sourceProviderId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTags: null == sourceTags
          ? _self.sourceTags
          : sourceTags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      sourceAuthorName: freezed == sourceAuthorName
          ? _self.sourceAuthorName
          : sourceAuthorName // ignore: cast_nullable_to_non_nullable
              as String?,
      intent: null == intent
          ? _self.intent
          : intent // ignore: cast_nullable_to_non_nullable
              as InteractionIntent,
      targetAuthorName: freezed == targetAuthorName
          ? _self.targetAuthorName
          : targetAuthorName // ignore: cast_nullable_to_non_nullable
              as String?,
      targetEntityId: freezed == targetEntityId
          ? _self.targetEntityId
          : targetEntityId // ignore: cast_nullable_to_non_nullable
              as String?,
      isFollowedAuthor: null == isFollowedAuthor
          ? _self.isFollowedAuthor
          : isFollowedAuthor // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloaded: null == isDownloaded
          ? _self.isDownloaded
          : isDownloaded // ignore: cast_nullable_to_non_nullable
              as bool,
      viewDurationMillis: null == viewDurationMillis
          ? _self.viewDurationMillis
          : viewDurationMillis // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [InteractionFlow].
extension InteractionFlowPatterns on InteractionFlow {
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
    TResult Function(_InteractionFlow value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow() when $default != null:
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
    TResult Function(_InteractionFlow value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow():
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
    TResult? Function(_InteractionFlow value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow() when $default != null:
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
            String flowId,
            DateTime timestamp,
            String sourceWallpaperId,
            String sourceProviderId,
            List<String> sourceTags,
            String? sourceAuthorName,
            InteractionIntent intent,
            String? targetAuthorName,
            String? targetEntityId,
            bool isFollowedAuthor,
            bool isDownloaded,
            int viewDurationMillis)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow() when $default != null:
        return $default(
            _that.flowId,
            _that.timestamp,
            _that.sourceWallpaperId,
            _that.sourceProviderId,
            _that.sourceTags,
            _that.sourceAuthorName,
            _that.intent,
            _that.targetAuthorName,
            _that.targetEntityId,
            _that.isFollowedAuthor,
            _that.isDownloaded,
            _that.viewDurationMillis);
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
            String flowId,
            DateTime timestamp,
            String sourceWallpaperId,
            String sourceProviderId,
            List<String> sourceTags,
            String? sourceAuthorName,
            InteractionIntent intent,
            String? targetAuthorName,
            String? targetEntityId,
            bool isFollowedAuthor,
            bool isDownloaded,
            int viewDurationMillis)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow():
        return $default(
            _that.flowId,
            _that.timestamp,
            _that.sourceWallpaperId,
            _that.sourceProviderId,
            _that.sourceTags,
            _that.sourceAuthorName,
            _that.intent,
            _that.targetAuthorName,
            _that.targetEntityId,
            _that.isFollowedAuthor,
            _that.isDownloaded,
            _that.viewDurationMillis);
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
            String flowId,
            DateTime timestamp,
            String sourceWallpaperId,
            String sourceProviderId,
            List<String> sourceTags,
            String? sourceAuthorName,
            InteractionIntent intent,
            String? targetAuthorName,
            String? targetEntityId,
            bool isFollowedAuthor,
            bool isDownloaded,
            int viewDurationMillis)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InteractionFlow() when $default != null:
        return $default(
            _that.flowId,
            _that.timestamp,
            _that.sourceWallpaperId,
            _that.sourceProviderId,
            _that.sourceTags,
            _that.sourceAuthorName,
            _that.intent,
            _that.targetAuthorName,
            _that.targetEntityId,
            _that.isFollowedAuthor,
            _that.isDownloaded,
            _that.viewDurationMillis);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InteractionFlow implements InteractionFlow {
  const _InteractionFlow(
      {required this.flowId,
      required this.timestamp,
      required this.sourceWallpaperId,
      required this.sourceProviderId,
      List<String> sourceTags = const [],
      this.sourceAuthorName,
      required this.intent,
      this.targetAuthorName,
      this.targetEntityId,
      this.isFollowedAuthor = false,
      this.isDownloaded = false,
      this.viewDurationMillis = 0})
      : _sourceTags = sourceTags;
  factory _InteractionFlow.fromJson(Map<String, dynamic> json) =>
      _$InteractionFlowFromJson(json);

  @override
  final String flowId;
  @override
  final DateTime timestamp;
  @override
  final String sourceWallpaperId;
  @override
  final String sourceProviderId;
  final List<String> _sourceTags;
  @override
  @JsonKey()
  List<String> get sourceTags {
    if (_sourceTags is EqualUnmodifiableListView) return _sourceTags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sourceTags);
  }

  @override
  final String? sourceAuthorName;
  @override
  final InteractionIntent intent;
  @override
  final String? targetAuthorName;
  @override
  final String? targetEntityId;
  @override
  @JsonKey()
  final bool isFollowedAuthor;
  @override
  @JsonKey()
  final bool isDownloaded;
  @override
  @JsonKey()
  final int viewDurationMillis;

  /// Create a copy of InteractionFlow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InteractionFlowCopyWith<_InteractionFlow> get copyWith =>
      __$InteractionFlowCopyWithImpl<_InteractionFlow>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InteractionFlowToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InteractionFlow &&
            (identical(other.flowId, flowId) || other.flowId == flowId) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.sourceWallpaperId, sourceWallpaperId) ||
                other.sourceWallpaperId == sourceWallpaperId) &&
            (identical(other.sourceProviderId, sourceProviderId) ||
                other.sourceProviderId == sourceProviderId) &&
            const DeepCollectionEquality()
                .equals(other.sourceTags, _sourceTags) &&
            (identical(other.sourceAuthorName, sourceAuthorName) ||
                other.sourceAuthorName == sourceAuthorName) &&
            (identical(other.intent, intent) || other.intent == intent) &&
            (identical(other.targetAuthorName, targetAuthorName) ||
                other.targetAuthorName == targetAuthorName) &&
            (identical(other.targetEntityId, targetEntityId) ||
                other.targetEntityId == targetEntityId) &&
            (identical(other.isFollowedAuthor, isFollowedAuthor) ||
                other.isFollowedAuthor == isFollowedAuthor) &&
            (identical(other.isDownloaded, isDownloaded) ||
                other.isDownloaded == isDownloaded) &&
            (identical(other.viewDurationMillis, viewDurationMillis) ||
                other.viewDurationMillis == viewDurationMillis));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        flowId,
        timestamp,
        sourceWallpaperId,
        sourceProviderId,
        const DeepCollectionEquality().hash(_sourceTags),
        sourceAuthorName,
        intent,
        targetAuthorName,
        targetEntityId,
        isFollowedAuthor,
        isDownloaded,
        viewDurationMillis);
  }

  @override
  String toString() {
    return 'InteractionFlow(flowId: $flowId, timestamp: $timestamp, sourceWallpaperId: $sourceWallpaperId, sourceProviderId: $sourceProviderId, sourceTags: $sourceTags, sourceAuthorName: $sourceAuthorName, intent: $intent, targetAuthorName: $targetAuthorName, targetEntityId: $targetEntityId, isFollowedAuthor: $isFollowedAuthor, isDownloaded: $isDownloaded, viewDurationMillis: $viewDurationMillis)';
  }
}

/// @nodoc
abstract mixin class _$InteractionFlowCopyWith<$Res>
    implements $InteractionFlowCopyWith<$Res> {
  factory _$InteractionFlowCopyWith(
          _InteractionFlow value, $Res Function(_InteractionFlow) _then) =
      __$InteractionFlowCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String flowId,
      DateTime timestamp,
      String sourceWallpaperId,
      String sourceProviderId,
      List<String> sourceTags,
      String? sourceAuthorName,
      InteractionIntent intent,
      String? targetAuthorName,
      String? targetEntityId,
      bool isFollowedAuthor,
      bool isDownloaded,
      int viewDurationMillis});
}

/// @nodoc
class __$InteractionFlowCopyWithImpl<$Res>
    implements _$InteractionFlowCopyWith<$Res> {
  __$InteractionFlowCopyWithImpl(this._self, this._then);

  final _InteractionFlow _self;
  final $Res Function(_InteractionFlow) _then;

  /// Create a copy of InteractionFlow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? flowId = null,
    Object? timestamp = null,
    Object? sourceWallpaperId = null,
    Object? sourceProviderId = null,
    Object? sourceTags = null,
    Object? sourceAuthorName = freezed,
    Object? intent = null,
    Object? targetAuthorName = freezed,
    Object? targetEntityId = freezed,
    Object? isFollowedAuthor = null,
    Object? isDownloaded = null,
    Object? viewDurationMillis = null,
  }) {
    return _then(_InteractionFlow(
      flowId: null == flowId
          ? _self.flowId
          : flowId // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sourceWallpaperId: null == sourceWallpaperId
          ? _self.sourceWallpaperId
          : sourceWallpaperId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceProviderId: null == sourceProviderId
          ? _self.sourceProviderId
          : sourceProviderId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTags: null == sourceTags
          ? _self._sourceTags
          : sourceTags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      sourceAuthorName: freezed == sourceAuthorName
          ? _self.sourceAuthorName
          : sourceAuthorName // ignore: cast_nullable_to_non_nullable
              as String?,
      intent: null == intent
          ? _self.intent
          : intent // ignore: cast_nullable_to_non_nullable
              as InteractionIntent,
      targetAuthorName: freezed == targetAuthorName
          ? _self.targetAuthorName
          : targetAuthorName // ignore: cast_nullable_to_non_nullable
              as String?,
      targetEntityId: freezed == targetEntityId
          ? _self.targetEntityId
          : targetEntityId // ignore: cast_nullable_to_non_nullable
              as String?,
      isFollowedAuthor: null == isFollowedAuthor
          ? _self.isFollowedAuthor
          : isFollowedAuthor // ignore: cast_nullable_to_non_nullable
              as bool,
      isDownloaded: null == isDownloaded
          ? _self.isDownloaded
          : isDownloaded // ignore: cast_nullable_to_non_nullable
              as bool,
      viewDurationMillis: null == viewDurationMillis
          ? _self.viewDurationMillis
          : viewDurationMillis // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
