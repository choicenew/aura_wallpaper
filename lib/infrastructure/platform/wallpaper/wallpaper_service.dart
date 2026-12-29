import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'platform/android_wallpaper_platform.dart';
import 'platform/ios_wallpaper_platform.dart';
import 'platform/linux_wallpaper_platform.dart';
import 'platform/wallpaper_platform_interface.dart';
import 'platform/windows_wallpaper_platform.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/repository/wallpaper_repository.dart';

part 'wallpaper_service.g.dart';

@riverpod
WallpaperService wallpaperService(Ref ref) {
  final wallpaperRepository = ref.watch(wallpaperRepositoryProvider);
  return WallpaperService(wallpaperRepository);
}

class WallpaperService {
  final WallpaperRepository _wallpaperRepository;
  final Uuid _uuid = const Uuid();
  late final WallpaperPlatform _platform;

  WallpaperService(this._wallpaperRepository) {
    if (Platform.isAndroid) {
      _platform = AndroidWallpaperPlatform();
    } else if (Platform.isIOS) {
      _platform = IOSWallpaperPlatform();
    } else if (Platform.isWindows) {
      _platform = WindowsWallpaperPlatform();
    } else if (Platform.isLinux) {
      _platform = LinuxWallpaperPlatform();
    } else {
      // Fallback or throw for unsupported platforms
      _platform =
          AndroidWallpaperPlatform(); // Default to avoid null, though logic should prevent usage
    }
  }

  Future<File?> downloadWallpaper(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final downloadDir = Directory('${dir.path}/downloads');
        if (!await downloadDir.exists()) {
          await downloadDir.create(recursive: true);
        }

        final fileName = '${_uuid.v4()}.jpg'; // Assume jpg for now
        final file = File('${downloadDir.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }
    } catch (e) {
      print('Error downloading wallpaper: $e');
    }
    return null;
  }

  Future<bool> setWallpaper(
    File file, {
    int location = 1, // 1: Home, 2: Lock, 3: Both (Mapping may vary)
  }) async {
    try {
      bool result = false;
      if (location == 1) {
        result = await _platform.setHomeScreenWallpaper(file.path);
      } else if (location == 2) {
        result = await _platform.setLockScreenWallpaper(file.path);
      } else if (location == 3) {
        result = await _platform.setBothWallpapers(file.path);
      }
      return result;
    } catch (e) {
      print('Error setting wallpaper: $e');
      return false;
    }
  }

  Future<void> processWallpaper(String url, String sourceName) async {
    final file = await downloadWallpaper(url);
    if (file != null) {
      final success =
          await setWallpaper(file, location: 1); // Default to home for now
      if (success) {
        // Log to history
        final asset = WallpaperEntity(
          url: url,
          sourceName: sourceName,
          timestamp: DateTime.now(),
          localPath: file.path,
        );
        await _wallpaperRepository.saveWallpaper(asset);
      }
    }
  }

  Future<bool> shareWallpaper(String url) async {
    final file = await downloadWallpaper(url);
    if (file != null) {
      final result = await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Check out this wallpaper! $url',
      );
      return result.status == ShareResultStatus.success;
    }
    return false;
  }

  Future<bool> saveWallpaperToGallery(String url) async {
    final file = await downloadWallpaper(url);
    if (file != null) {
      return await _platform.saveWallpaperToGallery(file.path);
    }
    return false;
  }
}
