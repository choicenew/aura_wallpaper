import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../domain/repository/plugin_repository.dart';

class BootstrapService {
  final PluginRepository _repository;
  // Updated key to force re-run for auto-discovery. Change this during dev to force reset.
  static const String _bootstrapKey = 'bootstrapped_v5085_packages';

  BootstrapService(this._repository);

  /// Auto-discovers and installs plugins (both Single File & Packages)
  Future<void> seedDefaultPlugins() async {
    final prefs = await SharedPreferences.getInstance();
    // Update key to force refresh for new package structure
    if (prefs.getBool(_bootstrapKey) ?? false) {
      print('[Bootstrap] Already bootstrapped ($_bootstrapKey).');
      return;
    }

    print("üöÄ [Bootstrap] Auto-discovering plugins...");

    final dir = await getApplicationDocumentsDirectory();
    final pluginRoot = Directory(p.join(dir.path, 'plugins'));
    if (!await pluginRoot.exists()) {
      await pluginRoot.create(recursive: true);
    }

    try {
      // 1. Load Asset Manifest
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = jsonDecode(manifestContent);
      final allAssets = manifestMap.keys.toList();

      // Track processed assets to avoid double-installing
      final Set<String> processedAssets = {};

      // --- A. Discovery: Packages (contain plugin.json) ---
      final packageconfigPaths =
          allAssets.where((k) => k.endsWith('/plugin.json'));

      for (final configPath in packageconfigPaths) {
        try {
          // Read metadata
          final jsonContent = await rootBundle.loadString(configPath);
          final metadata = jsonDecode(jsonContent);

          final id = metadata['id'] ??
              metadata['name']?.toLowerCase().replaceAll(' ', '_');
          // Important: Get directory prefix (e.g. assets/scripts/strategies/smart_strategy/)
          final packageAssetPrefix =
              configPath.substring(0, configPath.lastIndexOf('/') + 1);

          if (id == null) continue;

          print("Ôø?[Bootstrap] Found Package: ${metadata['name']} ($id)");

          // Create Package Directory
          final targetDir = Directory(p.join(pluginRoot.path, id));
          if (!await targetDir.exists()) {
            await targetDir.create(recursive: true);
          }

          // Find all assets belonging to this package
          final packageAssets =
              allAssets.where((k) => k.startsWith(packageAssetPrefix));

          for (final asset in packageAssets) {
            // Calculate relative path (e.g. src/neural_net.ht)
            final relativePath = asset.substring(packageAssetPrefix.length);
            if (relativePath.isEmpty) continue;

            // Load and Write
            final content = await rootBundle.loadString(asset);
            final targetFile = File(p.join(targetDir.path, relativePath));

            if (!await targetFile.parent.exists()) {
              await targetFile.parent.create(recursive: true);
            }
            await targetFile.writeAsString(content);
            processedAssets.add(asset); // Mark as done
          }

          // Register in DB
          // Path points to the Entry Point file
          final entryPoint = metadata['entryPoint'] ?? 'plugin.ht';
          final mainScriptPath = p.join(targetDir.path, entryPoint);

          final plugin = PluginEntity(
              identifier: id,
              name: metadata['name'],
              type: metadata['type'] ??
                  'STRATEGY', // Default to Strategy for packages currently
              path: mainScriptPath,
              isEnabled: true,
              version: metadata['version'] ?? '1.0.0',
              description: metadata['description'],
              configJson: null, // Config loaded dynamically usually
              maxPreload: metadata['maxPreload'] // Optional
              );
          await _repository.savePlugin(plugin);
          print("  ‚ú?Installed Package: $id");
        } catch (e) {
          print("  ‚ù?Failed package install ($configPath): $e");
        }
      }

      // --- B. Discovery: Legacy Single Files (*.ht) ---
      final legacyScripts = allAssets.where((key) =>
              key.startsWith('assets/scripts/') &&
              key.endsWith('.ht') &&
              !processedAssets
                  .contains(key) // Skip files already installed as packages
          );

      for (final assetPath in legacyScripts) {
        try {
          final code = await rootBundle.loadString(assetPath);

          // Regex Extraction (Legacy)
          final id = _extractVar(code, 'id');
          final name = _extractVar(code, 'name') ?? 'Unknown Plugin';
          final type = _extractVar(code, 'type') ??
              (code.contains('class Source') ? 'SOURCE' : 'STRATEGY');

          if (id == null) continue;

          // Write Flattened File
          final filename = "$id.ht";
          final filePath = p.join(pluginRoot.path, filename);
          await File(filePath).writeAsString(code);

          final plugin = PluginEntity(
            identifier: id,
            name: name,
            type: type,
            path: filePath,
            isEnabled: true,
            version: _extractVar(code, 'version') ?? '1.0.0',
            description: _extractVar(code, 'description'),
            configJson: null,
          );

          await _repository.savePlugin(plugin);
          print("‚ú?[Bootstrap] Installed Legacy: $name");
        } catch (e) {
          print("‚ù?[Bootstrap] Failed legacy ($assetPath): $e");
        }
      }

      await prefs.setBool(_bootstrapKey, true);
      print('[Bootstrap] ‚ú?All plugins synced.');
    } catch (e) {
      print("‚ù?[Bootstrap] Critical Failure: $e");
    }
  }

  String? _extractVar(String code, String varName) {
    final regex = RegExp(r"var\s+" +
        RegExp.escape(varName) +
        r"\s*=\s*['" +
        '"' +
        r"](.*?)['" +
        '"' +
        r"]");
    final match = regex.firstMatch(code);
    return match?.group(1);
  }
}

final bootstrapServiceProvider = Provider<BootstrapService>((ref) {
  return BootstrapService(ref.watch(pluginRepositoryProvider));
});
