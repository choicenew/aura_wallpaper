import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../feed_notifier.dart';
import '../feed_item_model.dart';

import 'waterfall_detail.dart';
import 'waterfall_ad_widget.dart';

import '../common/loading_skeleton.dart';

class WaterfallFeedWidget extends ConsumerStatefulWidget {
  const WaterfallFeedWidget({super.key});

  @override
  ConsumerState<WaterfallFeedWidget> createState() =>
      _WaterfallFeedWidgetState();
}

class _WaterfallFeedWidgetState extends ConsumerState<WaterfallFeedWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      ref.read(feedProvider.notifier).fetchNextBatch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedProvider);

    if (state.isLoading && state.items.isEmpty) {
      return const WaterfallLoadingSkeleton();
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(feedProvider.notifier).refreshFeed();
      },
      color: Theme.of(context).primaryColor,
      backgroundColor: Theme.of(context).cardColor,
      child: MasonryGridView.count(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final item = state.items[index];
          if (item.type == FeedItemType.ad) {
            return _buildAdItem();
          } else {
            return _buildWallpaperItem(context, item.wallpaper!, index);
          }
        },
      ),
    );
  }

  Widget _buildWallpaperItem(
      BuildContext context, WallpaperEntity wallpaper, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ImageDetailScreen(wallpaper: wallpaper),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Theme.of(context).cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: wallpaper.url,
                  memCacheWidth: 400, // Optimize memory usage for list view
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: Colors.grey[900],
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      ref.read(feedProvider.notifier).toggleLike(index);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        wallpaper.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: wallpaper.isFavorite ? Colors.red : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display Author if available
                  if (wallpaper.author != null && wallpaper.author!.isNotEmpty)
                    Text(
                      "@${wallpaper.author}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  // Display Source
                  Text(
                    "@${wallpaper.sourceName}",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[400],
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Display first tag if available
                  if (wallpaper.tags != null && wallpaper.tags!.isNotEmpty)
                    Text(
                      "#${wallpaper.tags!.first}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue[300],
                          ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdItem() {
    return const WaterfallAdWidget();
  }
}
