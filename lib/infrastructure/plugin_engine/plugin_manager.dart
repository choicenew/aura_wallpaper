import 'dart:io';
import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../domain/repository/plugin_repository.dart';
import 'package:pyro_source_js/pyro_source_js.dart';
import '../hetu/hetu_service.dart';
import '../js/js_plugin_executor.dart';
import 'package:hetu_script/value/struct/struct.dart';

part 'plugin_manager.g.dart';

@Riverpod(keepAlive: true)
PluginManager pluginManager(Ref ref) {
  final hetuService = ref.watch(hetuServiceProvider);
  final pluginRepository = ref.watch(pluginRepositoryProvider);
  final jsSourceExecutor = ref.watch(jsSourceExecutorProvider);
  return PluginManager(hetuService, pluginRepository, jsSourceExecutor: jsSourceExecutor);
}

class PluginManager {
  final HetuService _hetuService;
  final PluginRepository _pluginRepository;
  final JsSourceExecutor? _jsSourceExecutor;

  bool _isLoaded = false;

  PluginManager(this._hetuService, this._pluginRepository, {JsSourceExecutor? jsSourceExecutor}) : _jsSourceExecutor = jsSourceExecutor;

  /// Preheats a JS plugin directory using the injected [JsSourceExecutor].
  Future<void> loadJsPluginDirectory(String dirPath, {bool verifyChecksum = true}) async {
    final executor = _jsSourceExecutor;
    if (executor == null) return;
    await executor.preheatFromDirectory(dirPath, verifyChecksum: verifyChecksum);
  }

  // --- [API 1] 初始�?(兼容旧代�? ---
  Future<void> init() async {
    // PluginRegistry 绑定已在 HetuService.init() 中完�?
    await loadAllPlugins();
  }

  // --- [API 2] 加载所有插�?(从数据库) ---
  // 核心修改：只 eval 脚本作为模块，不再尝试实例化
  Future<void> loadAllPlugins() async {
    if (_isLoaded) return;
    print("[PluginManager] Loading all plugins from Database...");

    // 1. 从数据库获取所有启用的插件
    final plugins = await _pluginRepository.getAllPlugins();
    final enabledPlugins = plugins.where((p) => p.isEnabled);

    int loadedCount = 0;
    for (var plugin in enabledPlugins) {
      final success = await _runPluginScript(plugin.identifier, plugin.path);
      if (success) {
        loadedCount++;
        // [NEW] Sync metadata (like maxPreload) from script to DB
        await _extractAndRegisterMetadata(plugin.identifier, plugin.path);
      }
    }

    _isLoaded = true;
    print(
        "�?[PluginManager] Loaded $loadedCount/${enabledPlugins.length} plugin modules.");
  }

  // --- [API 3] 加载单个文件 (�?Installer/UI 调用) ---
  // 这个方法的职责是：【新安装】。它需要运行脚�?-> 提取信息 -> 存入数据�?
  Future<void> loadPlugin(File file) async {
    try {
      if (!await file.exists()) throw Exception("File not found: ${file.path}");

      final content = await file.readAsString();
      // 临时用文件名�?ID，后面会用脚本里的真�?ID 覆盖
      final tempId = file.uri.pathSegments.last.replaceAll('.ht', '');

      print("[PluginManager] Installing/Loading new file: $tempId");

      // 1. 运行脚本作为模块
      final bytes = _hetuService.hetu.compile(content);
      _hetuService.hetu.loadBytecode(bytes: bytes, module: tempId);

      // 2. 尝试提取元数据并注册到数据库
      // 使用动态导入来获取 manifest
      await _extractAndRegisterMetadata(tempId, file.path);

      print("�?[PluginManager] Plugin installed: $tempId");
    } catch (e) {
      print("�?Error loading plugin file ${file.path}: $e");
      rethrow; // 抛出异常�?UI 显示
    }
  }

  // --- [API 4] 提取元数据并注册到数据库 ---
  Future<void> _extractAndRegisterMetadata(
      String moduleId, String filePath) async {
    try {
      // 尝试通过动态导入获取插件的 manifest
      // 支持两种类型：Source �?Strategy
      // 提取 Manifest
      Map<String, dynamic>? manifest;
      String? type;
      final timestamp = DateTime.now().microsecondsSinceEpoch;
      // Sanitize ID for use as a Hetu alias (remove dots, etc)
      final safeId = moduleId.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');

      // [NEW] Hybrid Metadata Loading (Plugin.json)
      try {
        final file = File(filePath);
        final parentDir = file.parent;
        final jsonFile = File('${parentDir.path}/plugin.json');

        if (await jsonFile.exists()) {
          final content = await jsonFile.readAsString();
          final jsonMap = jsonDecode(content);
          if (jsonMap is Map<String, dynamic> && jsonMap['id'] != null) {
            manifest = jsonMap;
            // [FIX] Infer type from JSON to prevent unnecessary probing
            if (jsonMap['type'] != null) {
              type = jsonMap['type'].toString().toUpperCase();
            } else if (jsonMap['id'].toString().contains('source')) {
              type = 'SOURCE';
            } else if (jsonMap['id'].toString().contains('strategy')) {
              type = 'STRATEGY';
            }
          }
        }
      } catch (_) {}

      // Helper to convert HTStruct/Map to standard Map using bracket access duck-typing
      Map<String, dynamic>? convertToMap(dynamic result) {
        if (result == null) return null;
        if (result is Map) {
          try {
            return jsonDecode(jsonEncode(result));
          } catch (e) {
            return Map<String, dynamic>.from(result);
          }
        }
        if (result is HTStruct) {
          try {
            return jsonDecode(jsonEncode(result));
          } catch (e) {
            print('[PluginManager] HTStruct conversion failed: $e');
            return {};
          }
        }
        return null;
      }

      // 1. Try Source
      if (type == null) {
        final alias = 'src_${safeId}_$timestamp';
        try {
          final code = '''
            import 'module:$moduleId' as $alias;
            var instance = $alias.Source();
            instance.manifest();
          ''';
          // Use isolated module scope to avoid "Already Defined" errors
          final result = _hetuService.eval(code,
              module: 'probe_src_${moduleId}_$timestamp');

          print(
              '[DEBUG] Source Probe ($moduleId) returned: ${result?.runtimeType} | $result');

          if (result != null) {
            manifest = convertToMap(result);
            if (manifest != null) {
              type = 'SOURCE';
            } else {
              print('[DEBUG] Result conversion failed: $result');
            }
          }
        } catch (e) {
          print('[DEBUG] Source probe exception ($moduleId): $e');
        }
      }

      // 2. Try Strategy
      if (type == null) {
        final alias = 'str_${safeId}_$timestamp';
        try {
          final code = '''
            import 'module:$moduleId' as $alias;
            var instance = $alias.Strategy();
            instance.manifest();
          ''';
          final result = _hetuService.eval(code,
              module: 'probe_str_${moduleId}_$timestamp');

          print(
              '[DEBUG] Strategy Probe ($moduleId) returned: ${result?.runtimeType} | $result');

          if (result != null) {
            manifest = convertToMap(result);
            if (manifest != null) {
              type = 'STRATEGY';
            }
          }
        } catch (e) {
          print('[DEBUG] Strategy probe exception ($moduleId): $e');
        }
      }

      if (manifest == null || type == null) {
        print("⚠️ Could not extract manifest from module: $moduleId");
        return;
      }

      // 存入数据�?
      final id = manifest['id'] ?? moduleId;
      final existing = await _pluginRepository.getPlugin(id);

      // 3. Extract Max Preload
      int? maxPreload;
      String? icon; // [NEW]
      List<String>? supportedLanguages; // [NEW V2]
      String? defaultLanguage; // [NEW V2]

      // Extract Icon and Languages from Manifest via JSON
      if (manifest['icon'] != null) {
        icon = manifest['icon'].toString();
      }
      if (manifest['languages'] != null && manifest['languages'] is List) {
        supportedLanguages =
            (manifest['languages'] as List).map((e) => e.toString()).toList();
      }
      if (manifest['default_language'] != null) {
        defaultLanguage = manifest['default_language'].toString();
      }

      try {
        final alias = 'pre_${safeId}_$timestamp';
        final code = '''
          import 'module:$moduleId' as $alias;
          var instance = $alias.${type == 'SOURCE' ? 'Source' : 'Strategy'}();
          instance.maxPreload;
        ''';
        final res = _hetuService.eval(code,
            module: 'probe_pre_${moduleId}_$timestamp');
        if (res is int) maxPreload = res;
      } catch (_) {}

      if (existing != null) {
        print("ℹ️ Plugin already exists: $id. Updating metadata if needed.");
        var updatedPlugin = existing.copyWith(
          maxPreload: maxPreload,
          version: manifest['version'] ?? existing.version, // Sync Version
          icon: icon ?? existing.icon, // [NEW] Sync Icon
          supportedLanguages: supportedLanguages ??
              existing.supportedLanguages, // [NEW V2]Sync Languages
          defaultLanguage: defaultLanguage ??
              existing.defaultLanguage, // [NEW V2] Sync Default Lang
        );

        // [CRITICAL] Sync 'hidden' config fields
        try {
          if (updatedPlugin.configJson != null) {
            Map<String, dynamic> existingConfig =
                jsonDecode(updatedPlugin.configJson!);
            bool configChanged = false;

            final alias = 'cfg_${safeId}_$timestamp';
            final code = '''
              import 'module:$moduleId' as $alias;
              var instance = $alias.${type == 'SOURCE' ? 'Source' : 'Strategy'}();
              instance.getConfigSchema();
            ''';
            final schemaResult = _hetuService.eval(code,
                module: 'probe_cfg_${moduleId}_$timestamp');

            if (schemaResult is List) {
              for (var item in schemaResult) {
                try {
                  String? key;
                  String? type;
                  dynamic defaultValue;

                  if (item is Map) {
                    key = item['key'];
                    type = item['type'];
                    defaultValue = item['default'];
                  } else {
                    // Try bracket access for HTStruct
                    try {
                      key = item['key'];
                      type = item['type'];
                      defaultValue = item['default'];
                    } catch (_) {}
                  }

                  if (key != null) {
                    // Sync HIDDEN fields
                    if (type == 'hidden') {
                      if (defaultValue != null) {
                        existingConfig[key] = defaultValue;
                        configChanged = true;
                      }
                    }
                    // Sync MISSING keys
                    if (!existingConfig.containsKey(key)) {
                      existingConfig[key] = defaultValue ?? "";
                      configChanged = true;
                    }
                  }
                } catch (_) {}
              }
            }

            if (configChanged) {
              print("  🔄 Config schema updated for $id");
              updatedPlugin = updatedPlugin.copyWith(
                  configJson: jsonEncode(existingConfig));
            }
          }
        } catch (e) {
          print("  ⚠️ Check config update failed: $e");
        }

        if (updatedPlugin != existing) {
          await _pluginRepository.savePlugin(updatedPlugin);
          print("  💾 Saved updated plugin metadata for $id");
        }
        return;
      }

      var plugin = PluginEntity(
        identifier: id,
        name: manifest['name'] ?? id,
        type: type,
        path: filePath,
        isEnabled: true,
        version: manifest['version'] ?? '1.0.0',
        description: manifest['description'],
        configJson: null,
        maxPreload: maxPreload,
        icon: icon, // [NEW]
        supportedLanguages: supportedLanguages, // [NEW V2]
        defaultLanguage: defaultLanguage, // [NEW V2]
      );

      // Try to extract config schema if available
      try {
        final alias = 'init_${safeId}_$timestamp';
        final code = '''
          import 'module:$moduleId' as $alias;
          var instance = $alias.${type == 'SOURCE' ? 'Source' : 'Strategy'}();
          instance.getConfigSchema();
        ''';
        final schemaResult = _hetuService.eval(code,
            module: 'probe_init_${moduleId}_$timestamp');
        if (schemaResult is List) {
          // Convert schema list to a default JSON map for the config
          final Map<String, dynamic> defaultConfig = {};
          for (var item in schemaResult) {
            try {
              String? key;
              dynamic defaultValue;

              if (item is Map) {
                key = item['key'];
                defaultValue = item['default'];
              } else {
                try {
                  key = item['key'];
                  defaultValue = item['default'];
                } catch (_) {}
              }

              if (key != null) {
                defaultConfig[key] = defaultValue ?? "";
              }
            } catch (_) {}
          }

          if (defaultConfig.isNotEmpty) {
            plugin = plugin.copyWith(configJson: jsonEncode(defaultConfig));
          }
        }
      } catch (_) {
        // schema not found or error
      }

      await _pluginRepository.savePlugin(plugin);
      print('�?[PluginManager] Registered to DB: ${plugin.name} ($id)');
    } catch (e) {
      print('Error extracting metadata: $e');
    }
  }

  // --- [API 5] 更新插件配置 ---
  Future<void> updatePlugin(PluginEntity plugin) async {
    await _pluginRepository.savePlugin(plugin);
    print("�?[PluginManager] Plugin updated: ${plugin.identifier}");
  }

  // --- [API 6] 删除插件 ---
  Future<void> deletePlugin(String identifier) async {
    print("[PluginManager] Deleting plugin: $identifier");
    final plugin = await _pluginRepository.getPlugin(identifier);
    if (plugin == null) {
      print("⚠️ Plugin not found in DB: $identifier");
      return;
    }

    // 1. Delete from DB
    await _pluginRepository.deletePlugin(identifier);

    // 2. Delete files if applicable
    // Check if the plugin is installed in the user documents directory
    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final pluginsDir = Directory('${appDocDir.path}/plugins/$identifier');

      if (await pluginsDir.exists()) {
        await pluginsDir.delete(recursive: true);
        print("  Deleted plugin directory: ${pluginsDir.path}");
      } else {
        // Fallback: check if it's a single file in the path and delete it if it's in doc dir
        if (plugin.path.startsWith(appDocDir.path)) {
          final file = File(plugin.path);
          if (await file.exists()) {
            await file.delete();
            print("  Deleted plugin file: ${file.path}");
          }
        }
      }
    } catch (e) {
      print("�?Error deleting plugin files: $e");
    }
  }

  // --- 私有辅助方法 ---

  // 纯运行逻辑：读取文�?-> Eval as module
  // 不再尝试实例化，只将脚本注册为模�?
  Future<bool> _runPluginScript(String id, String path) async {
    final file = File(path);
    if (!await file.exists()) {
      print("⚠️ Plugin file missing for $id at $path");
      return false;
    }

    try {
      // [NEW] Package Mode Support
      // Detect if this is part of a package (folder with plugin.json)
      final dir = file.parent;
      final packageMetadata = File('${dir.path}/plugin.json');

      if (await packageMetadata.exists()) {
        print("  📦 Package detected at: ${dir.path}");
        // Load all OTHER .ht files as dependency modules first
        // This enables "import 'src/neural_net.ht'" to work naturally
        await _loadPackageDependencies(dir, file.path);
      }

      final content = await file.readAsString();

      // [FIX] Revert to single argument compile.
      final sourceName = file.uri.pathSegments.last;

      // 【关键】只 eval，不 invoke
      final bytes = _hetuService.hetu.compile(content);
      _hetuService.hetu.loadBytecode(bytes: bytes, module: id);
      print("  📦 Module registered: $id (Source: $sourceName)");
      return true;
    } catch (e) {
      print("  �?Failed to load module $id: $e");
      return false;
    }
  }

  // [NEW] Helper to recursively load package dependencies
  Future<void> _loadPackageDependencies(
      Directory rootDir, String mainFilePath) async {
    try {
      final List<FileSystemEntity> entities = rootDir.listSync(recursive: true);

      for (var entity in entities) {
        if (entity is File && entity.path.endsWith('.ht')) {
          // Skip the entry point (it will be loaded with the proper ID later)
          // Normalize paths to compare correctly
          if (entity.absolute.path == File(mainFilePath).absolute.path)
            continue;

          // Calculate relative path to use as Module Name
          // e.g. C:/.../smart_strategy/src/neural.ht -> src/neural.ht
          // This matches the "import 'src/neural.ht'" syntax
          var relativePath = entity.path.substring(rootDir.path.length);
          if (relativePath.startsWith(Platform.pathSeparator)) {
            relativePath = relativePath.substring(1);
          }
          // Force forward slashes for Hetu module names
          relativePath = relativePath.replaceAll('\\', '/');

          final content = await entity.readAsString();
          // [FIX] Revert to single argument compile.
          // We will handle relative imports by using module names (import 'module:src/...')
          final bytes = _hetuService.hetu.compile(content);

          // Load as a named module
          _hetuService.hetu
              .loadBytecode(bytes: bytes, module: relativePath);
          print("    └── Loaded dependency: $relativePath");
        }
      }
    } catch (e) {
      print("  ⚠️ Error loading package dependencies: $e");
    }
  }
}
