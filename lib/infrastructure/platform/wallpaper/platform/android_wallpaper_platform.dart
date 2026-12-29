import 'package:flutter/services.dart';
import 'wallpaper_platform_interface.dart';

class AndroidWallpaperPlatform extends WallpaperPlatform {
  static const MethodChannel _channel =
      MethodChannel('com.yours.aura_wallpaper/wallpaper');

  @override
  Future<bool> setHomeScreenWallpaper(String filePath) async {
    try {
      final bool result = await _channel
          .invokeMethod('setHomeScreenWallpaper', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setLockScreenWallpaper(String filePath) async {
    try {
      final bool result = await _channel
          .invokeMethod('setLockScreenWallpaper', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setBothWallpapers(String filePath) async {
    try {
      final bool result = await _channel
          .invokeMethod('setBothWallpapers', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  Future<bool> shareWallpaper(String filePath) async {
    try {
      final bool result =
          await _channel.invokeMethod('shareWallpaper', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  Future<bool> saveWallpaperToGallery(String filePath) async {
    try {
      final bool result = await _channel
          .invokeMethod('saveWallpaperToGallery', {'filePath': filePath});
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }
}
