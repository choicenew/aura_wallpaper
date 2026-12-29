import '../entities/wallpaper.dart';

abstract class WallpaperRepository {
  Future<void> saveWallpaper(WallpaperEntity wallpaper);
  Future<List<WallpaperEntity>> getHistory();
  Future<void> deleteWallpaper(String url);
  Future<Map<String, int>> getTagWeights();
  Future<List<String>> getLastShownTags();
  Future<List<String>> getBlacklistedTags(); // [NEW]
}
