import 'dart:convert';
import 'dart:io';
import 'package:aura_wallpaper/infrastructure/translation/translation_service.dart';

import 'package:hetu_script/value/struct/struct.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/plugin_executor.dart';
import '../../domain/repository/plugin_repository.dart';
import '../../data/local/isar_service.dart';
import 'hetu_service.dart';

part 'hetu_plugin_executor.g.dart';

/// Hetu 插件执行�?
/// 使用 Riverpod 3 代码生成，自动创�?Provider
@riverpod
IPluginExecutor pluginExecutor(Ref ref) {
  final hetuService = ref.watch(hetuServiceProvider);
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  final translationService = ref.watch(translationServiceProvider);
  return _HetuPluginExecutor(hetuService, pluginRepo, translationService);
}

/// 内部实现（私有类�?
class _HetuPluginExecutor implements IPluginExecutor {
  final HetuService _hetuService;
  final PluginRepository _pluginRepository;
  final TranslationService _translationService;

  _HetuPluginExecutor(
      this._hetuService, this._pluginRepository, this._translationService);

  @override
  Future<Map<String, dynamic>> executePlugin({
    required String pluginId,
    required String method,
    String? query,
    Map<String, dynamic>? params,
  }) async {
    final uniqueId = DateTime.now().microsecondsSinceEpoch;

    String argsCode = '';
    if (method == 'fetch') {
      final escapedQuery = (query ?? 'random').replaceAll("'", "\\'");
      final paramsJson = params != null ? jsonEncode(params) : '{}';
      argsCode = "'$escapedQuery', $paramsJson";
    } else if (method == 'search') {
      var finalQuery = query ?? '';

      // [Smart Translation Logic]
      try {
        final plugin = await _pluginRepository.getPlugin(pluginId);
        if (plugin != null) {
          final supported = plugin.supportedLanguages ?? ['en'];
          // Detect system language (simple prefix match, e.g. zh_CN -> zh)
          // [MOD] Support simulated locale for testing
          String systemLocale;
          if (params != null &&
              params.containsKey('simulate_locale') &&
              params['simulate_locale'] != null) {
            systemLocale = params['simulate_locale'];
            print(
                '[HetuPluginExecutor] 🧪 Using Simulated Locale: $systemLocale');
          } else {
            systemLocale = Platform.localeName.toLowerCase().split('_')[0];
          }

          // If plugin has explicit languages and DOES NOT support current system language
          // We attempt to translate to plugin's default or first supported language
          if (supported.isNotEmpty && !supported.contains(systemLocale)) {
            final targetLang = plugin.defaultLanguage ?? supported.first;
            if (targetLang != systemLocale) {
              print(
                  '[HetuPluginExecutor] Auto-Translating query "$finalQuery" from $systemLocale to $targetLang');
              finalQuery = await _translationService.translate(finalQuery,
                  targetLang: targetLang, sourceLang: systemLocale);
            }
          }
        }
      } catch (e) {
        print('[HetuPluginExecutor] Auto-Translation error: $e');
      }

      final escapedQuery = finalQuery.replaceAll("'", "\\'");
      final page = params?['page'] ?? 1;

      // [Mod] Fetch and pass config
      Map<String, dynamic> configMap = {};
      try {
        final plugin = await _pluginRepository.getPlugin(pluginId);
        if (plugin?.config != null) {
          configMap = plugin!.config!;
        }
      } catch (e) {
        print('[HetuPluginExecutor] Failed to fetch config for $pluginId: $e');
      }
      final configJsonStr = jsonEncode(configMap);

      argsCode = "'$escapedQuery', $page, config: $configJsonStr";
    } else if (method == 'getDetail') {
      final wallpaperId = params?['wallpaperId'] ?? '';
      argsCode = "'$wallpaperId'";
    }

    final glueCode = '''
      import 'module:$pluginId' as plugin_$uniqueId;
      var SourceClass_$uniqueId = plugin_$uniqueId.Source;
      var instance_$uniqueId = SourceClass_$uniqueId();
      instance_$uniqueId.init(null);
      instance_$uniqueId.$method($argsCode);
    ''';

    print('[HetuPluginExecutor] Executing $method on plugin: $pluginId');
    // print('[HetuPluginExecutor] Args: $argsCode');
    final result = await _hetuService.eval(glueCode);

    print('[HetuPluginExecutor] Got result from Hetu: $result');
    print('[HetuPluginExecutor] Result Runtime Type: ${result.runtimeType}');

    if (result is Map) {
      // Normalize nested HTStructs using JSON
      try {
        return jsonDecode(jsonEncode(result));
      } catch (e) {
        print('[HetuPluginExecutor] Map conversion failed: $e');
        return Map<String, dynamic>.from(result);
      }
    } else if (result is HTStruct) {
      // Convert HTStruct to standard Dart Map via JSON
      try {
        return jsonDecode(jsonEncode(result));
      } catch (e) {
        print('[HetuPluginExecutor] HTStruct conversion failed: $e');
        // Last resort: empty map or rethrow
        return {};
      }
    } else if (result is List) {
      // Force sanitize list to ensure clean Dart objects
      var cleanList = result;
      try {
        cleanList = jsonDecode(jsonEncode(result));
      } catch (e) {
        print('[HetuPluginExecutor] List sanitization failed: $e');
      }
      return {
        'results': cleanList,
        'method': method,
      };
    }

    throw Exception(
        'Plugin execution returned invalid type: ${result.runtimeType}');
  }
}
