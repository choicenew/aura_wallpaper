import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_source_js/pyro_source_js.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../domain/repository/plugin_repository.dart';
import '../js/js_plugin_executor.dart';

part 'plugin_manager.g.dart';

@Riverpod(keepAlive: true)
PluginManager pluginManager(Ref ref) {
  final pluginRepository = ref.watch(pluginRepositoryProvider);
  final jsSourceExecutor = ref.watch(jsSourceExecutorProvider);
  return PluginManager(pluginRepository, jsSourceExecutor: jsSourceExecutor);
}

class PluginManager {
  final PluginRepository _pluginRepository;
  final JsSourceExecutor? _jsSourceExecutor;

  bool _isLoaded = false;

  PluginManager(
    this._pluginRepository, {
    JsSourceExecutor? jsSourceExecutor,
  }) : _jsSourceExecutor = jsSourceExecutor;

  /// Preheats a JS plugin directory using the injected [JsSourceExecutor].
  Future<void> loadJsPluginDirectory(
    String dirPath, {
    bool verifyChecksum = true,
  }) async {
    final executor = _jsSourceExecutor;
    if (executor == null) return;
    await executor.preheatFromDirectory(dirPath, verifyChecksum: verifyChecksum);
  }

  /// Initializes the plugin manager and loads all enabled plugins.
  Future<void> init() async {
    await loadAllPlugins();
  }

  /// Loads all enabled plugins from the database into isolated JS runtimes.
  Future<void> loadAllPlugins() async {
    if (_isLoaded) return;
    debugPrint('[PluginManager] Loading all plugins from Database...');

    final plugins = await _pluginRepository.getAllPlugins();
    final enabledPlugins = plugins.where((p) => p.isEnabled);

    int loadedCount = 0;
    for (final plugin in enabledPlugins) {
      final source = await _runPluginScript(plugin);
      if (source != null) {
        loadedCount++;
        await _extractAndRegisterMetadata(
          plugin.identifier,
          plugin.path,
          preheatedSource: source,
        );
      }
    }

    _isLoaded = true;
    debugPrint(
        '[PluginManager] Loaded $loadedCount/${enabledPlugins.length} JS plugin modules.');
  }

  /// Installs and loads a single JS plugin file (or directory entry script).
  Future<void> loadPlugin(File file) async {
    try {
      if (!await file.exists()) {
        throw Exception('File not found: ${file.path}');
      }

      final fileName = file.uri.pathSegments.last;
      final tempId = fileName.replaceAll(RegExp(r'\.js$'), '');
      final parentManifest =
          File('${file.parent.path}${Platform.pathSeparator}manifest.json');

      debugPrint('[PluginManager] Installing/Loading new JS file: $tempId');

      PyroSource? source;
      if (await parentManifest.exists()) {
        source = await _jsSourceExecutor?.preheatFromDirectory(
          file.parent.path,
          verifyChecksum: true,
        );
      } else if (file.path.endsWith('.js')) {
        source = PyroSource(
          id: tempId,
          name: tempId,
          protocol: 'js',
          contentType: 'wallpaper',
          rawDefinition: file.path,
        );
        await _jsSourceExecutor?.preheatSource(source);
      } else {
        throw UnsupportedError(
          'Unsupported plugin file "$fileName". Only JavaScript (.js) plugins are supported.',
        );
      }

      await _extractAndRegisterMetadata(
        source?.id ?? tempId,
        file.path,
        preheatedSource: source,
      );

      debugPrint('[PluginManager] Plugin installed: ${source?.id ?? tempId}');
    } catch (e) {
      debugPrint('[PluginManager] Error loading plugin file ${file.path}: $e');
      rethrow;
    }
  }

  Future<void> _extractAndRegisterMetadata(
    String moduleId,
    String filePath, {
    PyroSource? preheatedSource,
  }) async {
    try {
      Map<String, dynamic>? manifest;
      String? type;

      final file = File(filePath);
      final parentDir = Directory(filePath).existsSync()
          ? Directory(filePath)
          : file.parent;

      // 1. Prefer manifest.json (standard Pyro JS plugin manifest)
      final jsManifestFile =
          File('${parentDir.path}${Platform.pathSeparator}manifest.json');
      if (await jsManifestFile.exists()) {
        try {
          final parsed = await JsPluginManifest.fromFile(jsManifestFile.path);
          manifest = <String, dynamic>{
            ...parsed.toJson(),
            ...parsed.extra,
          };
          type = _inferPluginType(manifest);
        } catch (e) {
          debugPrint('[PluginManager] Failed to parse manifest.json: $e');
        }
      }

      // 2. Fallback to legacy plugin.json metadata file
      if (manifest == null) {
        final legacyJsonFile =
            File('${parentDir.path}${Platform.pathSeparator}plugin.json');
        if (await legacyJsonFile.exists()) {
          try {
            final content = await legacyJsonFile.readAsString();
            final decoded = jsonDecode(content);
            if (decoded is Map && decoded['id'] != null) {
              manifest = Map<String, dynamic>.from(decoded);
              type = _inferPluginType(manifest);
            }
          } catch (e) {
            debugPrint('[PluginManager] Failed to parse plugin.json: $e');
          }
        }
      }

      // 3. Fallback to JS manifest() hook
      final executor = _jsSourceExecutor;
      final source = preheatedSource ??
          PyroSource(
            id: moduleId,
            name: moduleId,
            protocol: 'js',
            contentType: 'wallpaper',
            rawDefinition: filePath,
          );

      if (manifest == null && executor != null) {
        try {
          final jsManifest = await executor.fetchPluginManifest(source);
          if (jsManifest != null && jsManifest.isNotEmpty) {
            manifest = jsManifest;
            type = _inferPluginType(manifest);
          }
        } catch (e) {
          debugPrint('[PluginManager] JS manifest() probe failed ($moduleId): $e');
        }
      }

      if (manifest == null || type == null) {
        debugPrint(
            '[PluginManager] Could not extract manifest from module: $moduleId');
        return;
      }

      final id = manifest['id']?.toString() ?? moduleId;
      final existing = await _pluginRepository.getPlugin(id);

      final maxPreload = (manifest['maxPreload'] as num?)?.toInt();
      final icon = manifest['icon']?.toString();
      final supportedLanguages = manifest['languages'] is List
          ? (manifest['languages'] as List).map((e) => e.toString()).toList()
          : null;
      final defaultLanguage = (manifest['default_language'] ??
              manifest['defaultLanguage'])
          ?.toString();

      List<Map<String, dynamic>> schema = const [];
      if (executor != null) {
        try {
          schema = await executor.getConfigSchema(source);
        } catch (e) {
          debugPrint('[PluginManager] getConfigSchema failed for $id: $e');
        }
      }

      if (existing != null) {
        debugPrint(
            '[PluginManager] Plugin already exists: $id. Updating metadata if needed.');
        var updatedPlugin = existing.copyWith(
          maxPreload: maxPreload,
          version: manifest['version']?.toString() ?? existing.version,
          icon: icon ?? existing.icon,
          supportedLanguages:
              supportedLanguages ?? existing.supportedLanguages,
          defaultLanguage: defaultLanguage ?? existing.defaultLanguage,
        );

        try {
          if (updatedPlugin.configJson != null && schema.isNotEmpty) {
            final existingConfig = Map<String, dynamic>.from(
              jsonDecode(updatedPlugin.configJson!) as Map,
            );
            bool configChanged = false;

            for (final item in schema) {
              final key = item['key']?.toString();
              final fieldType = item['type']?.toString();
              final defaultValue = item['default'];

              if (key != null) {
                if (fieldType == 'hidden' && defaultValue != null) {
                  existingConfig[key] = defaultValue;
                  configChanged = true;
                }
                if (!existingConfig.containsKey(key)) {
                  existingConfig[key] = defaultValue ?? '';
                  configChanged = true;
                }
              }
            }

            if (configChanged) {
              debugPrint('[PluginManager] Config schema updated for $id');
              updatedPlugin = updatedPlugin.copyWith(
                configJson: jsonEncode(existingConfig),
              );
            }
          }
        } catch (e) {
          debugPrint('[PluginManager] Check config update failed: $e');
        }

        await _pluginRepository.savePlugin(updatedPlugin);
        debugPrint('[PluginManager] Saved updated plugin metadata for $id');
        return;
      }

      var plugin = PluginEntity(
        identifier: id,
        name: manifest['name']?.toString() ?? id,
        type: type,
        path: filePath,
        isEnabled: true,
        version: manifest['version']?.toString() ?? '1.0.0',
        description: manifest['description']?.toString(),
        configJson: null,
        maxPreload: maxPreload,
        icon: icon,
        supportedLanguages: supportedLanguages,
        defaultLanguage: defaultLanguage,
      );

      if (schema.isNotEmpty) {
        final Map<String, dynamic> defaultConfig = {};
        for (final item in schema) {
          final key = item['key']?.toString();
          if (key != null) {
            defaultConfig[key] = item['default'] ?? '';
          }
        }
        if (defaultConfig.isNotEmpty) {
          plugin = plugin.copyWith(configJson: jsonEncode(defaultConfig));
        }
      }

      await _pluginRepository.savePlugin(plugin);
      debugPrint('[PluginManager] Registered to DB: ${plugin.name} ($id)');
    } catch (e) {
      debugPrint('[PluginManager] Error extracting metadata: $e');
    }
  }

  String _inferPluginType(Map<String, dynamic> manifest) {
    final explicitType = manifest['type']?.toString().toUpperCase();
    if (explicitType == 'SOURCE' || explicitType == 'STRATEGY') {
      return explicitType!;
    }
    final contentType = manifest['contentType']?.toString().toLowerCase() ?? '';
    if (contentType == 'strategy') {
      return 'STRATEGY';
    }
    final id = manifest['id']?.toString().toLowerCase() ?? '';
    if (id.contains('strategy')) {
      return 'STRATEGY';
    }
    return 'SOURCE';
  }

  /// Persists updated plugin configuration.
  Future<void> updatePlugin(PluginEntity plugin) async {
    await _pluginRepository.savePlugin(plugin);
    debugPrint('[PluginManager] Plugin updated: ${plugin.identifier}');
  }

  /// Deletes a plugin from the DB, disposes its JS runtime, and removes files.
  Future<void> deletePlugin(String identifier) async {
    debugPrint('[PluginManager] Deleting plugin: $identifier');
    final plugin = await _pluginRepository.getPlugin(identifier);
    if (plugin == null) {
      debugPrint('[PluginManager] Plugin not found in DB: $identifier');
      return;
    }

    await _jsSourceExecutor?.disposeSource(identifier);
    await _pluginRepository.deletePlugin(identifier);

    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final pluginsDir = Directory('${appDocDir.path}/plugins/$identifier');

      if (await pluginsDir.exists()) {
        await pluginsDir.delete(recursive: true);
        debugPrint('[PluginManager] Deleted plugin directory: ${pluginsDir.path}');
      } else if (plugin.path.startsWith(appDocDir.path)) {
        final file = File(plugin.path);
        if (await file.exists()) {
          await file.delete();
          debugPrint('[PluginManager] Deleted plugin file: ${file.path}');
        }
      }
    } catch (e) {
      debugPrint('[PluginManager] Error deleting plugin files: $e');
    }
  }

  Future<PyroSource?> _runPluginScript(PluginEntity plugin) async {
    final executor = _jsSourceExecutor;
    if (executor == null) {
      return null;
    }

    try {
      final source = await executor.ensurePluginPreheated(plugin);
      if (source == null) {
        debugPrint(
          '[PluginManager] Skipping non-JS or missing plugin "${plugin.identifier}" at ${plugin.path}',
        );
        return null;
      }
      debugPrint('[PluginManager] Preheated JS module: ${plugin.identifier}');
      return source;
    } catch (e) {
      debugPrint(
          '[PluginManager] Failed to load JS module ${plugin.identifier}: $e');
      return null;
    }
  }
}
