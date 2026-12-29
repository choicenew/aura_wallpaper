import 'package:isar_community/isar.dart';
import '../../../domain/entities/wallpaper.dart';
import '../../../domain/repository/wallpaper_repository.dart';
import '../../models/isar_wallpaper_model.dart';

class IsarWallpaperRepository implements WallpaperRepository {
  final Isar _isar;

  IsarWallpaperRepository(this._isar);

  @override
  Future<void> saveWallpaper(WallpaperEntity wallpaper) async {
    final model = IsarWallpaperModel.fromEntity(wallpaper);
    await _isar.writeTxn(() async {
      await _isar.isarWallpaperModels.put(model);
    });
  }

  // [NEW] Helper for skipped tags
  Future<List<String>> getSkippedTags() async {
    // Defines "Skip" as viewed for less than 3 seconds
    final models = await _isar.isarWallpaperModels
        .filter()
        .viewDurationLessThan(3)
        .findAll();

    final Set<String> tags = {};
    for (var m in models) {
      if (m.tags != null) tags.addAll(m.tags!);
    }
    return tags.toList();
  }

  @override
  Future<List<WallpaperEntity>> getHistory() async {
    final models = await _isar.isarWallpaperModels.where().findAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> deleteWallpaper(String url) async {
    await _isar.writeTxn(() async {
      await _isar.isarWallpaperModels.filter().urlEqualTo(url).deleteAll();
    });
  }

  @override
  Future<Map<String, int>> getTagWeights() async {
    // Fetch last 100 wallpapers to calculate weights
    final models = await _isar.isarWallpaperModels
        .where()
        .sortByTimestampDesc()
        .limit(100)
        .findAll();

    final weights = <String, int>{};
    for (var model in models) {
      if (model.tags != null) {
        for (var tag in model.tags!) {
          weights[tag] = (weights[tag] ?? 0) + 1;
        }
      }
    }
    return weights;
  }

  @override
  Future<List<String>> getLastShownTags() async {
    final model = await _isar.isarWallpaperModels
        .where()
        .sortByTimestampDesc()
        .findFirst();
    return model?.tags ?? [];
  }

  @override
  Future<List<String>> getBlacklistedTags() async {
    final models = await _isar.isarWallpaperModels
        .filter()
        .isBlacklistedEqualTo(true)
        .findAll();

    final Set<String> tags = {};
    for (var m in models) {
      if (m.tags != null) tags.addAll(m.tags!);
    }
    return tags.toList();
  }
}
