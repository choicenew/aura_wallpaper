import 'dart:io';
import 'wallpaper_platform_interface.dart';

class LinuxWallpaperPlatform extends WallpaperPlatform {
  @override
  Future<bool> setHomeScreenWallpaper(String filePath) async {
    return await _setGnomeWallpaper(filePath);
  }

  @override
  Future<bool> setLockScreenWallpaper(String filePath) async {
    try {
      final result = await Process.run(
        'gsettings',
        [
          'set',
          'org.gnome.desktop.screensaver',
          'picture-uri',
          'file://$filePath'
        ],
      );
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> setBothWallpapers(String filePath) async {
    final home = await setHomeScreenWallpaper(filePath);
    final lock = await setLockScreenWallpaper(filePath);
    return home && lock;
  }

  @override
  Future<bool> shareWallpaper(String filePath) async {
    // Linux generic share not implemented yet
    return false;
  }

  @override
  Future<bool> saveWallpaperToGallery(String filePath) async {
    // Linux 'Gallery' is just the file system, usually handled by download download
    return true;
  }

  Future<bool> _setGnomeWallpaper(String filePath) async {
    try {
      // Try light mode
      await Process.run(
        'gsettings',
        [
          'set',
          'org.gnome.desktop.background',
          'picture-uri',
          'file://$filePath'
        ],
      );
      // Try dark mode
      await Process.run(
        'gsettings',
        [
          'set',
          'org.gnome.desktop.background',
          'picture-uri-dark',
          'file://$filePath'
        ],
      );
      return true;
    } catch (e) {
      return false;
    }
  }
}
