import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/infrastructure/search/search_service.dart';
import 'package:aura_wallpaper/domain/repository/wallpaper_repository.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/engine/engine_provider.dart';
import '../home/feed_item_model.dart';
import '../home/feed_notifier.dart'; // Reuse FeedState

part 'author_feed_notifier.g.dart';

class AuthorFeedArgs {
  final String authorName;
  final String sourceId;
  AuthorFeedArgs({required this.authorName, required this.sourceId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthorFeedArgs &&
          runtimeType == other.runtimeType &&
          authorName == other.authorName &&
          sourceId == other.sourceId;

  @override
  int get hashCode => authorName.hashCode ^ sourceId.hashCode;
}

@riverpod
class AuthorFeedNotifier extends _$AuthorFeedNotifier {
  late final SearchService _searchService;
  late final WallpaperRepository _repository;

  int _currentPage = 1;
  bool _hasMore = true;

  @override
  FeedState build(AuthorFeedArgs arg) {
    _searchService = ref.watch(searchServiceProvider);
    _repository = ref.watch(wallpaperRepositoryProvider);
    return FeedState();
  }

  Future<void> init() async {
    if (state.items.isEmpty) {
      await fetchNextBatch();
    }
  }

  Future<void> fetchNextBatch() async {
    if (state.isLoading || !_hasMore) return;
    state = state.copyWith(isLoading: true);

    try {
      final query = 'author:${arg.authorName}';
      print(
          '[AuthorFeed] Fetching page $_currentPage for $query from ${arg.sourceId}');

      final wallpapers =
          await _searchService.search(arg.sourceId, query, _currentPage);

      if (wallpapers.isEmpty) {
        _hasMore = false;
        state = state.copyWith(isLoading: false);
        return;
      }

      // Convert to FeedItems
      final newItems = wallpapers.map((w) => FeedItem.wallpaper(w)).toList();

      state = state.copyWith(
        items: [...state.items, ...newItems],
        isLoading: false,
      );

      _currentPage++;
    } catch (e) {
      print("[AuthorFeed] Fetch failed: $e");
      state = state.copyWith(isLoading: false);
    }
  }
}
