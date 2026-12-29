import 'package:isar_community/isar.dart';
import '../../domain/entities/plugin.dart';

part 'isar_plugin_model.g.dart';

@collection
class IsarPluginModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String identifier;
  late String name;
  late String type;
  late String path;
  late bool isEnabled;
  late String version;
  String? description;
  String? configJson;
  int priority = 0;
  int? maxPreload; // [NEW]
  String? icon; // [NEW]

  PluginEntity toEntity() {
    return PluginEntity(
      identifier: identifier,
      name: name,
      type: type,
      path: path,
      isEnabled: isEnabled,
      version: version,
      description: description,
      configJson: configJson,
      priority: priority,
      maxPreload: maxPreload,
      icon: icon,
    );
  }

  static IsarPluginModel fromEntity(PluginEntity entity) {
    return IsarPluginModel()
      ..identifier = entity.identifier
      ..name = entity.name
      ..type = entity.type
      ..path = entity.path
      ..isEnabled = entity.isEnabled
      ..version = entity.version
      ..description = entity.description
      ..configJson = entity.configJson
      ..priority = entity.priority
      ..maxPreload = entity.maxPreload
      ..icon = entity.icon;
  }
}
