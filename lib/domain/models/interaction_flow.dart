import 'package:freezed_annotation/freezed_annotation.dart';

part 'interaction_flow.freezed.dart';
part 'interaction_flow.g.dart';

/// Defines the user's specific intent when interacting with a wallpaper.
enum InteractionIntent {
  /// Viewing the wallpaper in detail (weak intent)
  /// Viewing the wallpaper in detail (weak intent)
  viewDetail,

  /// Zooming/Panning to inspect details (medium intent)
  inspect,

  /// Clicking author avatar/name to see more works (strong intent)
  openAuthor,

  /// Saving the image/wallpaper (conversion)
  save,

  /// Setting as wallpaper (strong conversion)
  setWallpaper,

  /// Sharing the content (social intent)
  share,

  /// Adding to a collection (long-term interest)
  collect,

  /// Liking the content (feedback)
  like,
}

/// Represents a complete "Cause-and-Effect" interaction chain.
/// Capture: Source (Where from) -> Intent (What done) -> Target (Where to)
@freezed
abstract class InteractionFlow with _$InteractionFlow {
  const factory InteractionFlow({
    required String flowId,
    required DateTime timestamp,

    // --- Source Context (Cause) ---
    required String sourceWallpaperId,
    required String sourceProviderId, // e.g., 'artstation', 'pixiv'
    @Default([]) List<String> sourceTags,
    String? sourceAuthorName,

    // --- Action (Intent) ---
    required InteractionIntent intent,

    // --- Target Context (Effect) ---
    // If navigating to author page
    String? targetAuthorName,

    // If navigating to collection or other entity
    String? targetEntityId,

    // --- Metrics (Outcome) ---
    // These might be updated later if the flow leads to a conversion
    @Default(false) bool isFollowedAuthor,
    @Default(false) bool isDownloaded,
    @Default(0) int viewDurationMillis,
  }) = _InteractionFlow;

  factory InteractionFlow.fromJson(Map<String, dynamic> json) =>
      _$InteractionFlowFromJson(json);
}
