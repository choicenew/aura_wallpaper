import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/isar_plugin_model.dart';
import '../models/isar_wallpaper_model.dart';
import '../models/isar_collection_model.dart';
import '../repository/isar/isar_plugin_repository.dart';
import '../repository/isar/isar_wallpaper_repository.dart';
import '../repository/isar/isar_collection_repository.dart';
import '../../domain/repository/plugin_repository.dart';
import '../../domain/repository/wallpaper_repository.dart';
import '../../domain/repository/collection_repository.dart';

import '../models/isar_feed_cache_item.dart';
import '../repository/isar/isar_feed_cache_repository.dart';
import 'package:aura_wallpaper/domain/repository/followed_author_repository.dart'; // [NEW]
import '../repository/isar/isar_followed_author_repository.dart'; // [NEW]

import 'package:aura_wallpaper/domain/entities/followed_author.dart'; // [NEW]
import '../models/user_interaction_entity.dart';
import '../models/user_profile_entity.dart'; // [NEW]

part 'isar_service.g.dart';

@Riverpod(keepAlive: true)
Isar isarInstance(Ref ref) {
  throw UnimplementedError('Isar instance must be initialized');
}

@Riverpod(keepAlive: true)
PluginRepository pluginRepository(Ref ref) {
  final isar = ref.watch(isarInstanceProvider);
  return IsarPluginRepository(isar);
}

@Riverpod(keepAlive: true)
WallpaperRepository wallpaperRepository(Ref ref) {
  final isar = ref.watch(isarInstanceProvider);
  return IsarWallpaperRepository(isar);
}

@Riverpod(keepAlive: true)
CollectionRepository collectionRepository(Ref ref) {
  final isar = ref.watch(isarInstanceProvider);
  return IsarCollectionRepository(isar);
}

@Riverpod(keepAlive: true)
IsarFeedCacheRepository feedCacheRepository(Ref ref) {
  final isar = ref.watch(isarInstanceProvider);
  return IsarFeedCacheRepository(isar);
}

@Riverpod(keepAlive: true)
FollowedAuthorRepository followedAuthorRepository(Ref ref) {
  final isar = ref.watch(isarInstanceProvider);
  return IsarFollowedAuthorRepository(isar);
}

class IsarService {
  static Future<Isar> init() async {
    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open([
      IsarPluginModelSchema,
      IsarWallpaperModelSchema,
      IsarCollectionModelSchema,
      IsarFeedCacheItemSchema,
      FollowedAuthorSchema,
      UserInteractionEntitySchema,
      UserProfileEntitySchema,
    ], directory: dir.path);
  }
}
