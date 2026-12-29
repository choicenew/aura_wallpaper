import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/presentation/author/author_feed_notifier.dart';
import 'package:aura_wallpaper/presentation/home/widgets/wallpaper_detail_page.dart';
import 'package:aura_wallpaper/presentation/home/common/wallpaper_card.dart';
import '../home/feed_item_model.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:aura_wallpaper/presentation/author/wallpaper_grid_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
// import 'package:aura_wallpaper/presentation/detail/wallpaper_detail_page.dart'; // REMOVED
import 'package:aura_wallpaper/presentation/author/author_profile_page.dart'; // Provides the notifier
// Provider is generated

class AuthorFeedPage extends ConsumerStatefulWidget {
  final String authorName;
  final String sourceId;
  final String? initialAvatarUrl;
  final String? authorUrl; // [NEW]

  const AuthorFeedPage({
    super.key,
    required this.authorName,
    required this.sourceId,
    this.initialAvatarUrl,
    this.authorUrl,
  });

  @override
  ConsumerState<AuthorFeedPage> createState() => _AuthorFeedPageState();
}

class _AuthorFeedPageState extends ConsumerState<AuthorFeedPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Trigger initial load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(authorFeedProvider(AuthorFeedArgs(
                  authorName: widget.authorName, sourceId: widget.sourceId))
              .notifier)
          .init();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authorFeedProvider(AuthorFeedArgs(
        authorName: widget.authorName, sourceId: widget.sourceId)));

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (state.items.isNotEmpty &&
                      state.items.first.wallpaper != null)
                    Opacity(
                      opacity: 0.6,
                      child: CachedNetworkImage(
                        imageUrl: state.items.first.wallpaper!.url,
                        fit: BoxFit.cover,
                        httpHeaders: state.items.first.wallpaper!.httpHeaders,
                      ),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 40, // Increased size
                          backgroundColor: Colors.grey[900],
                          backgroundImage: state.items.isNotEmpty &&
                                  state.items.first.wallpaper?.authorAvatar !=
                                      null
                              ? CachedNetworkImageProvider(
                                  state.items.first.wallpaper!.authorAvatar!,
                                  headers:
                                      state.items.first.wallpaper!.httpHeaders)
                              : null,
                          child: state.items.isEmpty
                              ? const Icon(Icons.person,
                                  size: 40, color: Colors.white54)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.authorName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(color: Colors.black45, blurRadius: 4)
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () => _openAuthorProfile(context),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.public,
                                        color: Colors.white70, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      'View Profile',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (state.isLoading && state.items.isEmpty)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.items.isEmpty)
            const SliverFillRemaining(
              child: Center(
                  child: Text("No artworks found",
                      style: TextStyle(color: Colors.white))),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(8.0),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childCount: state.items.length,
                itemBuilder: (context, index) {
                  if (index == state.items.length - 1 && !state.isLoading) {
                    // Auto load next page
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ref
                          .read(authorFeedProvider(AuthorFeedArgs(
                                  authorName: widget.authorName,
                                  sourceId: widget.sourceId))
                              .notifier)
                          .fetchNextBatch();
                    });
                  }

                  final item = state.items[index];
                  if (item.type != FeedItemType.wallpaper ||
                      item.wallpaper == null) {
                    return const SizedBox.shrink();
                  }

                  return WallpaperGridItem(
                    wallpaper: item.wallpaper!,
                    onTap: () {
                      // Navigate to detail page to fetch full images
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WallpaperDetailPage(
                            wallpaper: item.wallpaper!,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          if (state.isLoading && state.items.isNotEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  void _openAuthorProfile(BuildContext context) {
    // 1. Try to use valid URL from data
    String url = widget.authorUrl ?? '';

    // 2. If empty, try to get from fetched items (self-healing)
    if (url.isEmpty) {
      final state = ref.read(authorFeedProvider(AuthorFeedArgs(
          authorName: widget.authorName, sourceId: widget.sourceId)));

      if (state.items.isNotEmpty) {
        final firstItem = state.items.first;
        if (firstItem.type == FeedItemType.wallpaper &&
            firstItem.wallpaper?.authorUrl != null) {
          url = firstItem.wallpaper!.authorUrl!;
        }
      }
    }

    // 3. Fallback construction (last resort)
    // REMOVED at user request - prefer empty or error state if source fails to provide URL
    if (url.isEmpty) return;

    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => AuthorProfilePage(
        authorName: widget.authorName,
        url: url,
      ),
    ));
  }
}

// Wrapper to reuse our unified detail page logic
class WallpaperDetailWidgetWrapper extends ConsumerWidget {
  final WallpaperEntity wallpaper;
  final bool showBackButton;

  const WallpaperDetailWidgetWrapper({
    super.key,
    required this.wallpaper,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We can use WallpaperCard directly as it's the unified component now (since "Refactor WallpaperCard to be Smart")
    // Or WallpaperDetailPage if that was the "unified" one from walkthrough?
    // Let's check walkthrough.md: "Created `WallpaperDetailPage`... `ImmersiveFeedWidget` uses `WallpaperDetailPage`"
    // Wait, my recent task list said "Consolidate `WallpaperCard` in `common`... Refactor `WallpaperCard` to be Smart".
    // Let's verify if `WallpaperDetailPage` calls `WallpaperCard`.

    // Assuming WallpaperCard is the core smart widget.
    return WallpaperCard(
      wallpaper: wallpaper,
      showBackButton: showBackButton,
      adPlacement: 'author_feed',
    );
  }
}
