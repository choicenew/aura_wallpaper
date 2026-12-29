import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/wallpaper.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:aura_wallpaper/presentation/search/search_waterfall_item.dart';
import 'package:aura_wallpaper/infrastructure/search/search_service.dart';
import '../home/waterfall/waterfall_detail.dart';

// Search State
class SearchState {
  final List<WallpaperEntity> results;
  final bool isLoading;
  final String? error;

  SearchState({this.results = const [], this.isLoading = false, this.error});

  SearchState copyWith({
    List<WallpaperEntity>? results,
    bool? isLoading,
    String? error,
  }) {
    return SearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Search Notifier (Riverpod 3.0)
class SearchNotifier extends Notifier<SearchState> {
  late final SearchService _searchService;

  @override
  SearchState build() {
    _searchService = ref.watch(searchServiceProvider);
    return SearchState();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Hardcoded pluginId for now, or make it selectable
      // Assuming 'default_plugin' or similar.
      final results = await _searchService.search('default', query, 1);
      state = state.copyWith(results: results, isLoading: false);
    } catch (e) {
      state = SearchState(isLoading: false, error: e.toString());
    }
  }
}

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: theme.iconTheme,
        title: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Search wallpapers...',
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          style: theme.textTheme.titleLarge?.copyWith(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 18,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            ref.read(searchProvider.notifier).search(value);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ref.read(searchProvider.notifier).search(_controller.text);
            },
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text('Error: ${state.error}'))
              : MasonryGridView.count(
                  padding: const EdgeInsets.all(8),
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  itemCount: state.results.length,
                  itemBuilder: (context, index) {
                    final wallpaper = state.results[index];
                    return SearchWaterfallItem(
                      wallpaper: wallpaper,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                ImageDetailScreen(wallpaper: wallpaper),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
