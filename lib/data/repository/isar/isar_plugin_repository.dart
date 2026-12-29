import 'dart:convert';
import 'package:isar_community/isar.dart';
import '../../../domain/entities/plugin.dart';
import '../../../domain/repository/plugin_repository.dart';
import '../../models/isar_plugin_model.dart';

class IsarPluginRepository implements PluginRepository {
  final Isar _isar;

  IsarPluginRepository(this._isar);

  @override
  Future<void> savePlugin(PluginEntity plugin) async {
    final model = IsarPluginModel.fromEntity(plugin);
    await _isar.writeTxn(() async {
      await _isar.isarPluginModels.put(model);
    });
  }

  @override
  Future<List<PluginEntity>> getAllPlugins() async {
    final models = await _isar.isarPluginModels.where().findAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<PluginEntity?> getPlugin(String identifier) async {
    final model = await _isar.isarPluginModels
        .filter()
        .identifierEqualTo(identifier)
        .findFirst();
    return model?.toEntity();
  }

  @override
  Future<void> deletePlugin(String identifier) async {
    await _isar.writeTxn(() async {
      await _isar.isarPluginModels
          .filter()
          .identifierEqualTo(identifier)
          .deleteAll();
    });
  }

  @override
  Future<List<PluginEntity>> getPluginsByType(String type) async {
    final models =
        await _isar.isarPluginModels.filter().typeEqualTo(type).findAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> updatePluginStatus(String identifier,
      {required bool isEnabled}) async {
    await _isar.writeTxn(() async {
      final plugin = await _isar.isarPluginModels
          .filter()
          .identifierEqualTo(identifier)
          .findFirst();
      if (plugin != null) {
        plugin.isEnabled = isEnabled;
        await _isar.isarPluginModels.put(plugin);
      }
    });
  }

  @override
  Future<void> updatePluginPriority(String identifier, int priority) async {
    // Note: IsarPluginModel needs a priority field. If not present, this will fail.
    // Assuming we need to add it or use a workaround.
    // For now, let's assume we will add it to the model.
    await _isar.writeTxn(() async {
      final plugin = await _isar.isarPluginModels
          .filter()
          .identifierEqualTo(identifier)
          .findFirst();
      if (plugin != null) {
        plugin.priority = priority;
        await _isar.isarPluginModels.put(plugin);
      }
    });
  }

  @override
  Future<void> updatePluginConfig(
      String identifier, Map<String, dynamic> config) async {
    await _isar.writeTxn(() async {
      final plugin = await _isar.isarPluginModels
          .filter()
          .identifierEqualTo(identifier)
          .findFirst();
      if (plugin != null) {
        plugin.configJson = jsonEncode(config);
        await _isar.isarPluginModels.put(plugin);
      }
    });
  }
}
