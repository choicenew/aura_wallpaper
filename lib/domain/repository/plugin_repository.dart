import '../entities/plugin.dart';

abstract class PluginRepository {
  Future<void> savePlugin(PluginEntity plugin);
  Future<List<PluginEntity>> getAllPlugins();
  Future<List<PluginEntity>> getPluginsByType(String type);
  Future<PluginEntity?> getPlugin(String identifier);
  Future<void> deletePlugin(String identifier);
  Future<void> updatePluginStatus(String identifier, {required bool isEnabled});
  Future<void> updatePluginPriority(String identifier, int priority);
  Future<void> updatePluginConfig(
      String identifier, Map<String, dynamic> config);
}
