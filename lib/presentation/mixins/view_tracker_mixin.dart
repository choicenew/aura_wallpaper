import 'dart:async';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import '../delegates/interaction_delegate.dart';

/// Mixin to handle view dwell time tracking.
/// Can be used by Notifiers or Widgets.
mixin ViewTrackerMixin {
  DateTime? _viewStartTime;

  /// Call when a wallpaper becomes visible.
  void onWallpaperViewStarted() {
    _viewStartTime = DateTime.now();
  }

  /// Call when a wallpaper is no longer visible (scrolled away or closed).
  void onWallpaperViewEnded(
      WallpaperEntity? wallpaper, IInteractionDelegate delegate) {
    if (_viewStartTime == null || wallpaper == null) return;

    final duration = DateTime.now().difference(_viewStartTime!);
    _viewStartTime = null; // Reset immediately

    // Delegate the tracking logic
    delegate.onView(wallpaper, duration);
  }
}
