import 'package:flutter/services.dart';
import 'wallpaper_platform_interface.dart';

class WindowsWallpaperPlatform extends WallpaperPlatform {
  // ignore: unused_field
  static const MethodChannel _channel =
      MethodChannel('com.yours.aura_wallpaper/wallpaper');

  @override
  Future<bool> setHomeScreenWallpaper(String filePath) async {
    try {
      final bool result =
          await _channel.invokeMethod('setWallpaper', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setLockScreenWallpaper(String filePath) async {
    // Windows 10+ usually uses same API or requires more complex permission.
    // Mapping to home screen for now as per previous logic.
    return await setHomeScreenWallpaper(filePath);
  }

  @override
  Future<bool> setBothWallpapers(String filePath) async {
    return await setHomeScreenWallpaper(filePath);
  }

  @override
  Future<bool> shareWallpaper(String filePath) async {
    return false; // Not supported yet
  }

  @override
  Future<bool> saveWallpaperToGallery(String filePath) async {
    return false; // Not supported yet
  }
}
