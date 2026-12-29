import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/domain/entities/plugin.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import '../../../data/local/isar_service.dart';

final sourceManagerServiceProvider = Provider<SourceManagerService>((ref) {
  final pluginRepository = ref.watch(pluginRepositoryProvider);
  final pluginManager = ref.read(pluginManagerProvider);
  return SourceManagerService(pluginRepository, pluginManager);
});

class SourceManagerService {
  final PluginRepository _pluginRepository;
  final PluginManager _pluginManager;

  SourceManagerService(this._pluginRepository, this._pluginManager);

  Future<List<PluginEntity>> getSources() async {
    return _pluginRepository.getPluginsByType('SOURCE');
  }

  Future<void> toggleSource(String identifier, bool isEnabled) async {
    await _pluginRepository.updatePluginStatus(identifier,
        isEnabled: isEnabled);
  }

  Future<void> reorderPlugins(int oldIndex, int newIndex) async {
    // This requires getting all sources, reordering the list, and updating priorities
    // For now, we'll just fetch and update priorities sequentially
    // Note: This is a simplified implementation.
    final sources = await getSources();
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = sources.removeAt(oldIndex);
    sources.insert(newIndex, item);

    for (int i = 0; i < sources.length; i++) {
      await _pluginRepository.updatePluginPriority(sources[i].identifier, i);
    }
  }

  Future<void> deleteSource(String identifier) async {
    await _pluginManager.deletePlugin(identifier);
  }
}
