import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class WallpaperGridItem extends StatelessWidget {
  final WallpaperEntity wallpaper;
  final VoidCallback? onTap;

  const WallpaperGridItem({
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

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl:
                    wallpaper.url, // Entity does not have thumbnail, use url
                memCacheWidth: 400, // Optimize memory usage for grid view
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey.withOpacity(0.1),
                  child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
                httpHeaders: wallpaper.httpHeaders,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  if (wallpaper.tags != null && wallpaper.tags!.isNotEmpty)
                    Text(wallpaper.tags!.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withOpacity(0.6),
                              fontSize: 10,
                            )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
