abstract class WallpaperPlatform {
  Future<bool> setHomeScreenWallpaper(String filePath);
  Future<bool> setLockScreenWallpaper(String filePath);
  Future<bool> setBothWallpapers(String filePath);

  /// Shares the wallpaper file using system share sheet.
  Future<bool> shareWallpaper(String filePath);

  /// Saves the wallpaper to the system gallery/photos.
  Future<bool> saveWallpaperToGallery(String filePath);
}
