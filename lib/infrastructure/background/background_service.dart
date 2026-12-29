import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import 'package:workmanager/workmanager.dart';
import 'dart:io';
import '../../data/local/isar_service.dart';
import '../../data/repository/isar/isar_wallpaper_repository.dart';
import '../platform/wallpaper/wallpaper_service.dart';

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user_config.dart';
import '../../domain/entities/wallpaper.dart';
import '../../data/repository/isar/isar_collection_repository.dart';
import '../../data/models/isar_collection_model.dart';
import '../../data/models/isar_wallpaper_model.dart';
import 'package:isar_community/isar.dart'; // Import Isar for filters

import '../../data/repository/isar/isar_plugin_repository.dart';

const String fetchWallpaperTask = "fetchWallpaperTask";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case fetchWallpaperTask:
        print("Native: Background task started");

        try {
          // Initialize Services
          final isar = await IsarService.init();
          // ignore: unused_local_variable
          final pluginRepository = IsarPluginRepository(isar);
          final wallpaperRepository = IsarWallpaperRepository(isar);
          final wallpaperService = WallpaperService(wallpaperRepository);
          final collectionRepository = IsarCollectionRepository(isar);

          // Load UserConfig from SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          final configJson = prefs.getString('user_config');
          if (configJson == null) {
            print("Native: No user config found");
            return Future.value(true);
          }

          final config = UserConfig.fromJson(json.decode(configJson));

          // Auto-Change Home
          if (config.enableAutoChangeHome &&
              config.homeCollectionIds.isNotEmpty) {
            try {
              final wallpapers = await _getWallpapersFromCollections(
                  collectionRepository, isar, config.homeCollectionIds);
              if (wallpapers.isNotEmpty) {
                final randomWallpaper = (wallpapers..shuffle()).first;
                File? wallpaperFile;
                if (randomWallpaper.localPath != null &&
                    await File(randomWallpaper.localPath!).exists()) {
                  wallpaperFile = File(randomWallpaper.localPath!);
                } else {
                  wallpaperFile = await wallpaperService
                      .downloadWallpaper(randomWallpaper.url);
                }

                if (wallpaperFile != null) {
                  await wallpaperService.setWallpaper(wallpaperFile,
                      location: 1); // 1: Home
                  print("Native: Home wallpaper changed");
                }
              }
            } catch (e) {
              print("Native: Failed to change home wallpaper: $e");
            }
          }

          // Auto-Change Lock
          if (config.enableAutoChangeLock &&
              config.lockCollectionIds.isNotEmpty) {
            try {
              final wallpapers = await _getWallpapersFromCollections(
                  collectionRepository, isar, config.lockCollectionIds);
              if (wallpapers.isNotEmpty) {
                final randomWallpaper = (wallpapers..shuffle()).first;
                File? wallpaperFile;
                if (randomWallpaper.localPath != null &&
                    await File(randomWallpaper.localPath!).exists()) {
                  wallpaperFile = File(randomWallpaper.localPath!);
                } else {
                  wallpaperFile = await wallpaperService
                      .downloadWallpaper(randomWallpaper.url);
                }

                if (wallpaperFile != null) {
                  await wallpaperService.setWallpaper(wallpaperFile,
                      location: 2); // 2: Lock
                  print("Native: Lock wallpaper changed");
                }
              }
            } catch (e) {
              print("Native: Failed to change lock wallpaper: $e");
            }
          }

          print("Native: Background task finished");
        } catch (e) {
          print("Native: Background task failed: $e");
          return Future.value(false);
        }
        break;
    }
    return Future.value(true);
  });
}

Future<List<WallpaperEntity>> _getWallpapersFromCollections(
    IsarCollectionRepository repo,
    Isar isar,
    List<String> collectionIds) async {
  // Method 1: Get wallpapers by manually querying IsarWallpaperModels that match URLs in collections
  // efficient if we have many wallpapers.

  // Get all target collections
  final collections = await isar.isarCollectionModels
      .filter()
      .anyOf(collectionIds, (q, String id) => q.uuidEqualTo(id))
      .findAll();

  final allUrls = collections.expand((c) => c.wallpaperUrls).toSet();

  if (allUrls.isEmpty) return [];

  // Find wallpapers where url is in allUrls
  final savedWallpapers = await isar.isarWallpaperModels
      .filter()
      .anyOf(allUrls, (q, String url) => q.urlEqualTo(url))
      .findAll();

  return savedWallpapers.map((e) => e.toEntity()).toList();
}

class BackgroundService {
  static Future<void> init() async {
    await Workmanager().initialize(
      callbackDispatcher,
      // isInDebugMode: true, // Deprecated
    );
  }

  static Future<void> registerPeriodicTask() async {
    await Workmanager().registerPeriodicTask(
      "1",
      fetchWallpaperTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }
}
