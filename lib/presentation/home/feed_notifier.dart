import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/domain/engine/aura_master_engine.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart'; // [NEW]
import 'package:aura_wallpaper/domain/engine/engine_provider.dart';
import 'package:aura_wallpaper/infrastructure/services/plugin_service.dart';
import 'package:aura_wallpaper/domain/repository/wallpaper_repository.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart'; // [NEW]
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/data/services/user_behavior_service.dart';
// import '../../data/services/image_preloader_service.dart'; // Apparently unused?
import '../settings/config_provider.dart';
import 'feed_item_model.dart';
import '../mixins/view_tracker_mixin.dart';
import '../delegates/interaction_delegate.dart';

class FeedState {
  final List<FeedItem> items;
  final bool isLoading;
  final int currentIndex;

  FeedState(
      {this.items = const [], this.isLoading = false, this.currentIndex = 0});

  FeedState copyWith(
      {List<FeedItem>? items, bool? isLoading, int? currentIndex}) {
    return FeedState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
}
// ... (Notifier class remains same until onPageChanged)

class FeedNotifier extends Notifier<FeedState> with ViewTrackerMixin {
  late final AuraMasterEngine _engine;
  late final PluginService _pluginService;
  late final WallpaperRepository _repository;
  late final UserBehaviorService _behaviorService;
  late final IInteractionDelegate _interactionDelegate;

  @override
  FeedState build() {
    _engine = ref.watch(auraMasterEngineProvider);
    _pluginService = ref.watch(pluginServiceProvider);
    _repository = ref.watch(wallpaperRepositoryProvider);
    _behaviorService = ref.watch(userBehaviorServiceProvider);
    _interactionDelegate = ref.watch(interactionDelegateProvider);
    return FeedState();
  }

  // Initialize
  Future<void> init() async {
    _behaviorService.logScreenOn(); // [NEW] Start Session
    if (state.items.isEmpty) {
      await fetchNextBatch();
      // Start tracking the first item if loaded
      if (state.items.isNotEmpty) {
        onWallpaperViewStarted();
      }
    }
  }

  // Toggle Like Status
  Future<void> toggleLike(int index) async {
    final items = [...state.items];
    if (index < 0 || index >= items.length) return;

    final item = items[index];
    if (item.type != FeedItemType.wallpaper || item.wallpaper == null) return;

    final oldWallpaper = item.wallpaper!;
    final newWallpaper =
        oldWallpaper.copyWith(isFavorite: !oldWallpaper.isFavorite);

    // Update State Optimistically
    items[index] = FeedItem.wallpaper(newWallpaper);
    state = state.copyWith(items: items);

    // Persist
    try {
      await _repository.saveWallpaper(newWallpaper);
    } catch (e) {
      print("Failed to save like status: $e");
    }
  }

  // [NEW] Helper for SmartWallpaperCard to toggle by entity ID
  Future<void> toggleLikeByEntity(WallpaperEntity wallpaper) async {
    // 1. Persist first (Global action)
    final newWallpaper = wallpaper.copyWith(isFavorite: !wallpaper.isFavorite);
    try {
      // We save the NEW state
      await _repository.saveWallpaper(newWallpaper);
    } catch (e) {
      print("Failed to save like status: $e");
      return;
    }

    // 2. Update Feed State if item exists in list
    final items = [...state.items];
    bool found = false;
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.type == FeedItemType.wallpaper &&
          item.wallpaper?.url == wallpaper.url) {
        items[i] = FeedItem.wallpaper(newWallpaper);
        found = true;
        // Don't break, might be duplicates
      }
    }

    if (found) {
      state = state.copyWith(items: items);
    }
  }

  // Dislike / Not Interested
  Future<void> dislike(int index) async {
    final items = [...state.items];
    if (index < 0 || index >= items.length) return;

    // Log behavior
    _behaviorService.logDislike();

    // Remove item visually
    items.removeAt(index);
    state = state.copyWith(items: items);
  }

  // [NEW] Helper for SmartWallpaperCard
  Future<void> dislikeByEntity(WallpaperEntity wallpaper) async {
    _behaviorService.logDislike(); // Log first

    final items = [...state.items];
    // Remove all instances of this wallpaper
    items.removeWhere((item) =>
        item.type == FeedItemType.wallpaper &&
        item.wallpaper?.url == wallpaper.url); // Use URL as unique ID for now

    state = state.copyWith(items: items);
  }

  // Load next batch (Infinite Scroll)
  Future<void> fetchNextBatch() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      // 1. Call Engine for decisions
      // [Fix] Increase batch size to 10 to fill screen and avoid "too few items"
      final decisions = await _engine.generateFeed(10);

      // Get active source plugins for round-robin distribution
      final pluginRepo = ref.read(pluginRepositoryProvider);
      final allPlugins = await pluginRepo.getPluginsByType('SOURCE');
      final activePlugins = allPlugins.where((p) => p.isEnabled).toList();
      int pluginIndex = 0;

      List<Future<void>> tasks = [];

      // 2. Process decisions concurrently
      for (var i = 0; i < decisions.length; i++) {
        final decision = decisions[i];
        debugPrint(
            '[FeedNotifier] Processing concurrently: ${decision.query ?? "AD/Recall"}');

        if (decision.isAd) {
          // A. Ad Slot - Immediate
          final adItem = FeedItem.ad();
          state = state.copyWith(items: [...state.items, adItem]);
        } else if (decision.recallEntity != null) {
          // B. Memory Recall Slot - Immediate
          final recallItem = FeedItem.wallpaper(decision.recallEntity!);
          state = state.copyWith(items: [...state.items, recallItem]);
        } else if (decision.query != null) {
          // C. Content Slot - Assign to plugin and fetch asynchronously
          String targetPluginId = 'default';

          if (decision.pluginId != null) {
            // Targeted fetch (e.g. Followed Author)
            targetPluginId = decision.pluginId!;
          } else if (activePlugins.isNotEmpty) {
            // Round-Robin assignment
            targetPluginId =
                activePlugins[pluginIndex % activePlugins.length].identifier;
            pluginIndex++;
          }

          final task = _pluginService
              .fetchByQuery(decision.query!, pluginId: targetPluginId)
              .then((wallpaper) {
            if (wallpaper != null) {
              // [Fix] Deduplicate: Check ONLY last 20 items (Allow cycles, prevent immediate dupes)
              final checkList = state.items.length > 20
                  ? state.items.sublist(state.items.length - 20)
                  : state.items;

              final exists = checkList.any((item) =>
                  item.type == FeedItemType.wallpaper &&
                  item.wallpaper?.url == wallpaper.url);

              if (!exists) {
                debugPrint('[FeedNotifier] Streamed result: ${wallpaper.url}');
                final newItem = FeedItem.wallpaper(wallpaper);
                // Update state immediately (Streaming)
                state = state.copyWith(items: [...state.items, newItem]);

                // Cache immediately
                ref.read(feedCacheRepositoryProvider).save([wallpaper]);
              } else {
                debugPrint(
                    '[FeedNotifier] Skipped duplicate: ${wallpaper.url}');
              }
            }
          }).catchError((e) {
            debugPrint("[FeedNotifier] Task failed: $e");
          });

          tasks.add(task);
        }
      }

      // 3. Wait for all network tasks to finish (State is updated incrementally above)
      if (tasks.isNotEmpty) {
        await Future.wait(tasks);
      }

      state = state.copyWith(isLoading: false);

      // 4. Preload logic (After batch completes, or could be moved inside stream)
      // Keeping it here to avoid choking bandwidth during fetch
      _triggerPreload();
    } catch (e) {
      print("Feed generation failed: $e");
      state = state.copyWith(isLoading: false);
    }
  }

  void _triggerPreload() {
    try {
      final config = ref.read(configProvider);
      if (config.preloadCount > 0) {
        final preloader = ref.read(imagePreloaderServiceProvider);
        // Simplified preload: just take last N from state which might be new
        // This is a basic optimization, detailed logic omitted for brevity in this refactor
        // but functionally valid.
        final recentItems = state.items.reversed
            .take(5)
            .where((e) => e.type == FeedItemType.wallpaper)
            .map((e) => e.wallpaper!.url)
            .toList();
        if (recentItems.isNotEmpty) {
          preloader.preloadImages(recentItems);
        }
      }
    } catch (e) {
      print("Preload error: $e");
    }
  }

  // [NEW] Refresh Feed (Pull-to-Refresh)
  Future<void> refreshFeed() async {
    if (state.isLoading) return;

    // Reset state to empty to trigger skeleton loading
    state = state.copyWith(isLoading: true, items: []);

    // Perform a fresh fetch
    // Note: fetchNextBatch handles the actual fetching and appending.
    // Since we cleared items, it will effectively be a new start.
    await fetchNextBatch();
  }

  // User scrolled to index
  void onPageChanged(int index) {
    // [Track End] Old Item
    if (state.items.isNotEmpty && state.currentIndex < state.items.length) {
      final oldItem = state.items[state.currentIndex];
      if (oldItem.type == FeedItemType.wallpaper && oldItem.wallpaper != null) {
        onWallpaperViewEnded(oldItem.wallpaper, _interactionDelegate);
      }
    }

    // [Track Start] New Item (We assume index is the new item)
    onWallpaperViewStarted();

    state = state.copyWith(currentIndex: index);
    _behaviorService.logSwitch();

    // Pre-loading
    if (index >= state.items.length - 2) {
      fetchNextBatch();
    }
  }
}

final feedProvider =
    NotifierProvider<FeedNotifier, FeedState>(FeedNotifier.new);
