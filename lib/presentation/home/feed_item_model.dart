import '../../domain/entities/wallpaper.dart';

enum FeedItemType { wallpaper, ad }

class FeedItem {
  final FeedItemType type;
  final WallpaperEntity? wallpaper; // Entity for wallpaper content
  final String? adId; // Ad Unit ID for ads

  FeedItem.wallpaper(this.wallpaper)
      : type = FeedItemType.wallpaper,
        adId = null;
  FeedItem.ad()
      : type = FeedItemType.ad,
        wallpaper = null,
        adId = null; // Ad ID is handled by AdManager
}
