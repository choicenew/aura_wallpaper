import 'package:pyro_algorithm_recommend/pyro_algorithm_recommend.dart';
import '../../domain/entities/wallpaper.dart';
import '../../domain/entities/plugin.dart';

/// Wraps [WallpaperEntity] to conform to [PyroContent].
class PyroContentAdapter implements PyroContent {
  final WallpaperEntity entity;

  PyroContentAdapter(this.entity);

  @override
  String get id =>
      entity.url; // Use URL as unique ID for now, or entity.id if reliable

  @override
  Map<String, double> get tags {
    final rawTags = entity.tags ?? [];
    // Default weight 1.0 for all tags
    return {for (var t in rawTags) t: 1.0};
  }

  @override
  bool get isFavorite => entity.isFavorite;
}

/// Wraps [PluginEntity] to conform to [PyroPlugin].
class PyroPluginAdapter implements PyroPlugin {
  final PluginEntity entity;

  PyroPluginAdapter(this.entity);

  @override
  String get id => entity.identifier;

  @override
  // Try to parse baseUrl from config or metadata, else null
  String? get baseUrl {
    final conf = entity.config;
    if (conf != null && conf.containsKey('base_url')) {
      return conf['base_url'] as String?;
    }
    return null;
  }

  @override
  // Try to check NSFW flag from config, else false
  bool get isNsfw {
    final conf = entity.config;
    if (conf != null && conf.containsKey('nsfw')) {
      return conf['nsfw'] == true;
    }
    // Also check for 'r18' in identifier for legacy scripts
    if (entity.identifier.toLowerCase().contains('r18')) return true;
    return false;
  }
}
