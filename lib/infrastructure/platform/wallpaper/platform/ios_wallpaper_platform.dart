import 'package:flutter/services.dart';
import 'wallpaper_platform_interface.dart';

class IOSWallpaperPlatform extends WallpaperPlatform {
  static const MethodChannel _channel =
      MethodChannel('com.yours.aura_wallpaper/wallpaper');

  @override
  Future<bool> setHomeScreenWallpaper(String filePath) async {
    // iOS doesn't support setting wallpaper directly without user interaction.
    // We will try to share the image or save it to photos.
    return await _shareOrSave(filePath);
  }

  @override
  Future<bool> setLockScreenWallpaper(String filePath) async {
    return await _shareOrSave(filePath);
  }

  @override
  Future<bool> setBothWallpapers(String filePath) async {
    return await _shareOrSave(filePath);
  }

  @override
  Future<bool> shareWallpaper(String filePath) async {
    return await _shareOrSave(filePath);
  }

  @override
  Future<bool> saveWallpaperToGallery(String filePath) async {
    // iOS logic for share/save is currently unified in the native side under 'shareWallpaper'
    // but in future we should separate them. For now, calling same channel method.
    return await _shareOrSave(filePath);
  }

  Future<bool> _shareOrSave(String filePath) async {
    try {
      final bool result =
          await _channel.invokeMethod('shareWallpaper', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }
}
