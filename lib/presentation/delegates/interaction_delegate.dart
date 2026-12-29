import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/models/interaction_flow.dart';
import 'package:aura_wallpaper/data/services/user_behavior_service.dart';
import 'package:aura_wallpaper/presentation/author/author_feed_page.dart';
import 'package:aura_wallpaper/presentation/home/widgets/add_to_collection_sheet.dart';
import 'package:uuid/uuid.dart';

/// Delegate interface for handling user interactions on wallpapers.
/// This separates UI (Widget) from Logic (Navigation + Tracking).
abstract class IInteractionDelegate {
  /// User wants to see more works by this author.
  void onOpenAuthor(BuildContext context, WallpaperEntity wallpaper);

  /// User wants to view full details of the wallpaper.
  void onOpenDetail(BuildContext context, WallpaperEntity wallpaper);

  /// User wants to save/download the wallpaper.
  void onSave(BuildContext context, WallpaperEntity wallpaper);

  /// User wants to set the wallpaper.
  void onSetWallpaper(BuildContext context, WallpaperEntity wallpaper);

  /// User liked the wallpaper.
  void onLike(WallpaperEntity wallpaper);

  /// User dwelled on the wallpaper (Passive Interaction).
  void onView(WallpaperEntity wallpaper, Duration duration);

  /// User inspected the wallpaper (Zoom/Pan).
  void onInspect(WallpaperEntity wallpaper);
}

final interactionDelegateProvider = Provider<IInteractionDelegate>((ref) {
  final behaviorService = ref.watch(userBehaviorServiceProvider);
  return InteractionDelegateImpl(behaviorService);
});

class InteractionDelegateImpl implements IInteractionDelegate {
  final UserBehaviorService _behaviorService;
  final _uuid = const Uuid();

  InteractionDelegateImpl(this._behaviorService);

  @override
  void onOpenAuthor(BuildContext context, WallpaperEntity wallpaper) {
    if (wallpaper.author == null) return;

    // 1. Construct Flow (Context + Intent)
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      sourceTags: wallpaper.tags ?? [],
      sourceAuthorName: wallpaper.author,
      intent: InteractionIntent.openAuthor,
      targetAuthorName: wallpaper.author,
    );

    // 2. Track (Async)
    _behaviorService.trackFlow(flow);

    // 3. Execute Navigation
    // Using the existing AuthorFeedPage
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => AuthorFeedPage(
        authorName: wallpaper.author!,
        sourceId: wallpaper.sourceId ?? 'unknown',
        initialAvatarUrl: wallpaper.authorAvatar,
        authorUrl: wallpaper.authorUrl,
      ),
    ));
  }

  @override
  void onOpenDetail(BuildContext context, WallpaperEntity wallpaper) {
    // Current app implementation often opens detail immediately or is already in detail.
    // This method is for when we move from grid -> detail.

    // 1. Track
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.viewDetail,
    );
    _behaviorService.trackFlow(flow);

    // Navigation logic handled by caller usually for simple transitions,
    // but if we centralize, we would put push(WallpaperDetailPage) here.
    // For now, let's keep it tracking-only if navigation is complex,
    // or we will refactor GridItem to use this later.
  }

  @override
  void onLike(WallpaperEntity wallpaper) {
    // Like is a pure interaction, no navigation
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.like,
      sourceTags: wallpaper.tags ?? [],
      sourceAuthorName: wallpaper.author,
    );

    _behaviorService.trackFlow(flow);
    // Note: Actual "Like" state toggle is handled by FeedNotifier.
    // This delegate is responsible for the *Analytics* side of the interaction.
  }

  @override
  void onSave(BuildContext context, WallpaperEntity wallpaper) {
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.save,
    );
    _behaviorService.trackFlow(flow);

    // Trigger Save Logic (Can be moved here or kept in UI helper)
    // For "Clean UI", we should ideally move the service call here too,
    // but let's strictly follow the plan: UI calls Delegate, Delegate calls Tracking.
    // The actual "Download" logic might still reside in a Utils class or Service.
    // For this Phase 1, we will trust the UI to call the WallpaperService for the actual action,
    // OR we can expose a method in this delegate if we want to be purists.
  }

  @override
  void onSetWallpaper(BuildContext context, WallpaperEntity wallpaper) {
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.setWallpaper,
    );
    _behaviorService.trackFlow(flow);

    // But that requires BuildContext.
  }

  @override
  void onView(WallpaperEntity wallpaper, Duration duration) {
    // Only track significant views (e.g., > 1 second)
    if (duration.inMilliseconds < 1000) return;

    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.viewDetail,
      viewDurationMillis: duration.inMilliseconds,
      sourceTags: wallpaper.tags ?? [],
      sourceAuthorName: wallpaper.author,
    );
    _behaviorService.trackFlow(flow);
  }

  @override
  void onInspect(WallpaperEntity wallpaper) {
    // Zooming is a strong indicator of interest (stronger than just view)
    final flow = InteractionFlow(
      flowId: _uuid.v4(),
      timestamp: DateTime.now(),
      sourceWallpaperId: wallpaper.id ?? 'unknown_id',
      sourceProviderId: wallpaper.sourceId ?? 'unknown',
      intent: InteractionIntent.inspect,
      sourceTags: wallpaper.tags ?? [],
      sourceAuthorName: wallpaper.author,
    );
    _behaviorService.trackFlow(flow);
  }
}
