import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/infrastructure/platform/wallpaper/wallpaper_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/repository/wallpaper_repository.dart';
import 'package:aura_wallpaper/presentation/home/feed_notifier.dart';
import 'package:aura_wallpaper/presentation/home/widgets/add_to_collection_sheet.dart';
import 'package:aura_wallpaper/presentation/home/common/author_follow_button.dart';
import 'feed_action_sidebar.dart';
import 'dislike_button.dart';
import 'app_banner_ad.dart';
import '../../search/search_page.dart';
import 'package:aura_wallpaper/presentation/delegates/interaction_delegate.dart';

/// SMART Wallpaper Card Widget
/// Used in Immersive Feed and Waterfall Detail.
/// Handles all business logic internally (Like, Save, Collect, Dislike).
class WallpaperCard extends ConsumerStatefulWidget {
  final WallpaperEntity wallpaper;
  // Callbacks are removed - logic is internal!
  final VoidCallback? onDoubleTap;
  // We keep onDoubleTap mainly for gesture conflict resolution if parent needs it,
  // but now the card handles the 'Like' action on double tap itself.

  final bool showBackButton;
  final bool showSearchButton;
  final String adPlacement;

  const WallpaperCard({
    super.key,
    required this.wallpaper,
    this.onDoubleTap,
    this.showBackButton = false,
    this.showSearchButton = false,
    this.adPlacement = 'wallpaper',
  });

  @override
  ConsumerState<WallpaperCard> createState() => _WallpaperCardState();
}

class _WallpaperCardState extends ConsumerState<WallpaperCard> {
  late final TransformationController _transformationController;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background Image with Smart Double Tap
        GestureDetector(
          onDoubleTap: () {
            _handleLike(context, ref);
            widget.onDoubleTap?.call();
          },
          child: InteractiveViewer(
            transformationController: _transformationController,
            minScale: 1.0,
            maxScale: 5.0,
            onInteractionEnd: (details) {
              // Gesture Monitor: Check for significant zoom (Inspect Intent)
              final scale = _transformationController.value.getMaxScaleOnAxis();
              if (scale > 1.2) {
                ref
                    .read(interactionDelegateProvider)
                    .onInspect(widget.wallpaper);
              }
            },
            child: Container(
              color:
                  Colors.black, // Ensure background is black for letterboxing
              width: double.infinity,
              height: double.infinity,
              child: _buildWallpaperContent(),
            ),
          ),
        ),

        // Bottom Gradient
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 200,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.8), Colors.transparent],
              ),
            ),
          ),
        ),

        // Action Buttons (Right)
        Positioned(
          right: 16,
          bottom: 180,
          child: FeedActionSidebar(
            isFavorite: widget.wallpaper.isFavorite,
            onLike: () => _handleLike(context, ref),
            onSave: () => _handleSave(context, ref),
            onShare: () => _handleShare(context, ref),
            onCollect: () => _handleCollectionAction(context, ref),
            onSetWallpaper: () => _handleSetWallpaper(context, ref),
          ),
        ),

        // Dislike Button (Left - Unified Position)
        Positioned(
          bottom: 300,
          left: 40,
          child: DislikeButton(
            onTap: () => _handleDislike(context, ref),
          ),
        ),

        // Info (Left)
        Positioned(
          left: 16,
          bottom: 110,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.wallpaper.author != null &&
                  widget.wallpaper.author!.isNotEmpty &&
                  widget.wallpaper.author!.toLowerCase() != 'unknown')
                Row(
                  mainAxisSize: MainAxisSize.min, // Keep compact
                  children: [
                    // Clickable Avatar + Name
                    GestureDetector(
                      onTap: () {
                        ref
                            .read(interactionDelegateProvider)
                            .onOpenAuthor(context, widget.wallpaper);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.wallpaper.authorAvatar != null &&
                              widget.wallpaper.authorAvatar!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundImage: CachedNetworkImageProvider(
                                    widget.wallpaper.authorAvatar!,
                                    headers: widget.wallpaper.httpHeaders),
                                backgroundColor: Colors.grey[800],
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              "@${widget.wallpaper.author}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  shadows: [
                                    Shadow(color: Colors.black, blurRadius: 4)
                                  ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Follow Button (No Navigation)
                    AuthorFollowButton(
                      authorName: widget.wallpaper.author!,
                      sourceId: widget.wallpaper.sourceId,
                      authorAvatar: widget.wallpaper.authorAvatar,
                    ),
                  ],
                ),
              Text(
                "@${widget.wallpaper.sourceName}",
                style: TextStyle(
                    color: (widget.wallpaper.author != null &&
                            widget.wallpaper.author!.isNotEmpty)
                        ? Colors.white70
                        : Colors.white,
                    fontWeight: (widget.wallpaper.author != null &&
                            widget.wallpaper.author!.isNotEmpty)
                        ? FontWeight.normal
                        : FontWeight.bold,
                    fontSize: (widget.wallpaper.author != null &&
                            widget.wallpaper.author!.isNotEmpty)
                        ? 12
                        : 16),
              ),
              const SizedBox(height: 8),
              if (widget.wallpaper.tags != null &&
                  widget.wallpaper.tags!.isNotEmpty)
                Text(
                  widget.wallpaper.tags!.map((e) => "#$e").join("  "),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),

        // Back Button (Optional)
        if (widget.showBackButton)
          Positioned(
            top: 40,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, shadows: [
                Shadow(
                    offset: Offset(0, 1),
                    blurRadius: 4.0,
                    color: Colors.black54)
              ]),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

        // Search Button (Optional)
        if (widget.showSearchButton)
          Positioned(
            top: 40,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white, shadows: [
                Shadow(
                    offset: Offset(0, 1),
                    blurRadius: 4.0,
                    color: Colors.black54)
              ]),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SearchPage()),
                );
              },
            ),
          ),

        // Banner Ad (Bottom Overlay)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: AppBannerAd(
            placement: widget.adPlacement,
          ),
        ),
      ],
    );
  }

  // --- Internal Business Logic ---

  void _handleSetWallpaper(BuildContext context, WidgetRef ref) {
    ref
        .read(interactionDelegateProvider)
        .onSetWallpaper(context, widget.wallpaper);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                "Set Wallpaper",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.white70),
              title: const Text("Home Screen",
                  style: TextStyle(color: Colors.white)),
              onTap: () => _applyWallpaper(context, ref, 1),
            ),
            ListTile(
              leading: const Icon(Icons.lock, color: Colors.white70),
              title: const Text("Lock Screen",
                  style: TextStyle(color: Colors.white)),
              onTap: () => _applyWallpaper(context, ref, 2),
            ),
            ListTile(
              leading: const Icon(Icons.smartphone, color: Colors.white70),
              title: const Text("Home & Lock",
                  style: TextStyle(color: Colors.white)),
              onTap: () => _applyWallpaper(context, ref, 3),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _applyWallpaper(
      BuildContext context, WidgetRef ref, int location) async {
    Navigator.of(context).pop(); // Close sheet

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Setting wallpaper..."),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      final service = ref.read(wallpaperServiceProvider);
      // Download first
      final file = await service.downloadWallpaper(widget.wallpaper.url);
      if (file != null) {
        // Set
        final success = await service.setWallpaper(file, location: location);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Wallpaper set successfully!")),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Failed to set wallpaper.")),
            );
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to download image.")),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  void _handleLike(BuildContext context, WidgetRef ref) {
    ref.read(interactionDelegateProvider).onLike(widget.wallpaper);
    ref.read(feedProvider.notifier).toggleLikeByEntity(widget.wallpaper);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Liked!'), duration: Duration(milliseconds: 500)),
    );
  }

  Future<void> _handleSave(BuildContext context, WidgetRef ref) async {
    ref.read(interactionDelegateProvider).onSave(context, widget.wallpaper);
    // Save logic
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saving to gallery...')),
      );
      final success = await ref
          .read(wallpaperServiceProvider)
          .saveWallpaperToGallery(widget.wallpaper.url);
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to Gallery!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _handleShare(BuildContext context, WidgetRef ref) async {
    // Share logic
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preparing to share...')),
      );
      final success = await ref
          .read(wallpaperServiceProvider)
          .shareWallpaper(widget.wallpaper.url);

      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        if (!success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Share failed.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _handleDislike(BuildContext context, WidgetRef ref) {
    ref.read(feedProvider.notifier).dislikeByEntity(widget.wallpaper);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Marked as not interested'),
        duration: Duration(milliseconds: 800),
      ),
    );
    // If we are in a detail view (pushed stack), we might want to pop
    if (widget.showBackButton) {
      Navigator.of(context).pop();
    }
  }

  void _handleCollectionAction(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(collectionRepositoryProvider);
    await repository.getAllCollections();

    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AddToCollectionSheet(wallpaper: widget.wallpaper),
      );
    }
  }

  Widget _buildWallpaperContent() {
    // [Smart Strategy V2] Canvas Rendering
    if (widget.wallpaper.contentType == 'canvas' ||
        widget.wallpaper.url.startsWith('canvas:')) {
      final colorHex = widget.wallpaper.primaryColor ?? '#000000';
      // Parse Hex
      final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

      return Container(
        color: color,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.palette_outlined,
                  size: 60, color: Colors.white.withOpacity(0.5)),
              const SizedBox(height: 16),
              const Text(
                "System Canvas",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
              )
            ],
          ),
        ),
      );
    }

    // Default Image Rendering
    return CachedNetworkImage(
      imageUrl: widget.wallpaper.url,
      fit: BoxFit.contain, // Show original image
      placeholder: (context, url) => Container(color: Colors.grey[900]),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.error, color: Colors.white)),
      httpHeaders: widget.wallpaper.httpHeaders,
    );
  }
}
