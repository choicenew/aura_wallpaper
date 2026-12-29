import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class SearchWaterfallItem extends StatelessWidget {
  final WallpaperEntity wallpaper;
  final VoidCallback? onTap;

  const SearchWaterfallItem({
    super.key,
    required this.wallpaper,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Title fallback: Title -> First Tag -> Untitled
    final String title = wallpaper.title ??
        ((wallpaper.tags != null && wallpaper.tags!.isNotEmpty)
            ? wallpaper.tags!.first
            : 'Untitled');

    final String? author = wallpaper.author;
    final int views = wallpaper.viewsCount ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Theme.of(context).cardColor,
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: wallpaper.url,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: Colors.grey[900],
                    child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                  httpHeaders: wallpaper.httpHeaders,
                ),
                // View Count Badge (Optional, added for "richer" info)
                if (views > 0)
                  Positioned(
                    bottom: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.remove_red_eye,
                              color: Colors.white, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            _formatCount(views),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Author Row
                  if (author != null && author.isNotEmpty)
                    Row(
                      children: [
                        if (wallpaper.authorAvatar != null &&
                            wallpaper.authorAvatar!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: CircleAvatar(
                              radius: 8,
                              backgroundImage: CachedNetworkImageProvider(
                                  wallpaper.authorAvatar!,
                                  headers: wallpaper.httpHeaders),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            "@$author",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color
                                      ?.withOpacity(0.8),
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                  // Source Name (like WaterfallFeed)
                  if (author == null || author.isEmpty)
                    Text(
                      "@${wallpaper.sourceName}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[400],
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
