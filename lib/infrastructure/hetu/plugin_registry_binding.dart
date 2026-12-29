import 'package:hetu_script/hetu_script.dart';
import 'package:hetu_script/binding.dart';

class PluginRegistryBinding extends HTExternalClass {
  final dynamic _manager;

  PluginRegistryBinding(this._manager) : super('PluginRegistry');

  @override
  dynamic memberGet(String varName,
      {String? from, bool isRecursive = false, bool ignoreUndefined = false}) {
    switch (varName) {
      case 'register':
        return (
            {List<dynamic> positionalArgs = const [],
            Map<String, dynamic> namedArgs = const {}}) {
          // 【核心修复】绝对防御：判空
          if (positionalArgs.isNotEmpty) {
            _manager.registerPlugin(positionalArgs.first);
          } else {
            print("⚠️ PluginRegistry.register called without arguments");
          }
        };
      default:
        throw HTError.undefined(varName);
    }
  }
}
