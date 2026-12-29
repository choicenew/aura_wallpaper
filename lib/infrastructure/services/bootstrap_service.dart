import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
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
  static const String _bootstrapKey = 'bootstrapped_v6000_js_plugins';

  BootstrapService(this._repository);

  /// Auto-discovers and installs bundled Flutter JS plugins from `assets/plugins_js/`.
  Future<void> seedDefaultPlugins() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_bootstrapKey) ?? false) {
      debugPrint('[Bootstrap] Already bootstrapped ($_bootstrapKey).');
      return;
    }

    debugPrint('[Bootstrap] Auto-discovering JS plugins...');

    final dir = await getApplicationDocumentsDirectory();
    final pluginRoot = Directory(p.join(dir.path, 'plugins'));
    if (!await pluginRoot.exists()) {
      await pluginRoot.create(recursive: true);
    }

    try {
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final allAssets = assetManifest.listAssets();

      final manifestPaths = allAssets.where(
        (k) => k.startsWith('assets/plugins_js/') && k.endsWith('/manifest.json'),
      );

      for (final manifestPath in manifestPaths) {
        try {
          final jsonContent = await rootBundle.loadString(manifestPath);
          final metadata = jsonDecode(jsonContent) as Map<String, dynamic>;

          final id = metadata['id']?.toString();
          if (id == null || id.isEmpty) continue;

          final packageAssetPrefix =
              manifestPath.substring(0, manifestPath.lastIndexOf('/') + 1);
          final targetDir = Directory(p.join(pluginRoot.path, id));
          if (!await targetDir.exists()) {
            await targetDir.create(recursive: true);
          }

          final packageAssets =
              allAssets.where((k) => k.startsWith(packageAssetPrefix));

          for (final asset in packageAssets) {
            final relativePath = asset.substring(packageAssetPrefix.length);
            if (relativePath.isEmpty) continue;

            final content = await rootBundle.loadString(asset);
            final targetFile = File(p.join(targetDir.path, relativePath));
            if (!await targetFile.parent.exists()) {
              await targetFile.parent.create(recursive: true);
            }
            await targetFile.writeAsString(content);
          }

          final plugin = PluginEntity(
            identifier: id,
            name: metadata['name']?.toString() ?? id,
            type: 'SOURCE',
            path: targetDir.path,
            isEnabled: true,
            version: metadata['version']?.toString() ?? '1.0.0',
            description: metadata['description']?.toString(),
            configJson: jsonEncode(<String, dynamic>{
              'protocol': metadata['protocol'] ?? 'js',
              'entry': metadata['entry'] ?? 'source.js',
              if (metadata['checksumSha256'] != null)
                'checksumSha256': metadata['checksumSha256'],
              if (metadata['baseUrl'] != null) 'baseUrl': metadata['baseUrl'],
            }),
          );
          await _repository.savePlugin(plugin);
          debugPrint('[Bootstrap] Installed JS plugin: $id');
        } catch (e) {
          debugPrint('[Bootstrap] Failed JS plugin install ($manifestPath): $e');
        }
      }

      await prefs.setBool(_bootstrapKey, true);
      debugPrint('[Bootstrap] All JS plugins synced.');
    } catch (e) {
      debugPrint('[Bootstrap] Critical Failure: $e');
    }
  }
}

final bootstrapServiceProvider = Provider<BootstrapService>((ref) {
  return BootstrapService(ref.watch(pluginRepositoryProvider));
});
