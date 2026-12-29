import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../plugin_engine/plugin_manager.dart';

/// Plugin installer - handles GitHub URLs, ZIP files, and local `.js` plugin scripts.
class PluginInstaller {
  final PluginManager _pluginManager;

  PluginInstaller(this._pluginManager);

  /// Install from URL (supports GitHub repo auto-conversion).
  Future<void> installFromUrl(String inputUrl) async {
    String targetUrl = inputUrl;

    if (inputUrl.contains('github.com') && !inputUrl.endsWith('.zip')) {
      if (targetUrl.endsWith('/')) {
        targetUrl = targetUrl.substring(0, targetUrl.length - 1);
      }
      targetUrl = '$targetUrl/archive/refs/heads/main.zip';
      debugPrint('[Installer] Auto-converted to GitHub archive: $targetUrl');
    }

    debugPrint('[Installer] Downloading: $targetUrl');
    final response = await http.get(Uri.parse(targetUrl));
    if (response.statusCode != 200) {
      throw Exception('Download failed: ${response.statusCode}');
    }

    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_plugin.zip');
    await tempFile.writeAsBytes(response.bodyBytes);

    await _installFromZipFile(tempFile);
  }

  /// Install from local file picker (ZIP or `.js`).
  Future<void> installFromLocalPicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'js'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final ext = p.extension(file.path).toLowerCase();

      if (ext == '.zip') {
        await _installFromZipFile(file);
      } else if (ext == '.js') {
        await _installSingleScript(file);
      }
    }
  }

  /// Install from ZIP file containing `manifest.json` and JS entry script.
  Future<void> _installFromZipFile(File zipFile) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    ArchiveFile? manifestFile;
    for (final file in archive) {
      if (file.name.endsWith('manifest.json')) {
        manifestFile = file;
        break;
      }
    }

    if (manifestFile == null) {
      throw Exception('Invalid plugin package: manifest.json not found');
    }

    final manifestContent = utf8.decode(manifestFile.content as List<int>);
    final manifest = jsonDecode(manifestContent) as Map<String, dynamic>;
    final String pluginId = manifest['id'].toString();

    final appDocDir = await getApplicationDocumentsDirectory();
    final installDir = Directory('${appDocDir.path}/plugins/$pluginId');
    if (await installDir.exists()) {
      await installDir.delete(recursive: true);
    }
    await installDir.create(recursive: true);

    for (final file in archive) {
      if (file.isFile) {
        final cleanName = file.name.split('/').last;
        if (cleanName.isEmpty) continue;

        final data = file.content as List<int>;
        File('${installDir.path}/$cleanName')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data);
      }
    }

    final entry = manifest['entry']?.toString() ?? 'source.js';
    final entryFile = File(p.join(installDir.path, entry));
    if (await entryFile.exists()) {
      await _pluginManager.loadPlugin(entryFile);
    } else {
      final jsFiles = installDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.js'))
          .toList();
      if (jsFiles.isNotEmpty) {
        await _pluginManager.loadPlugin(jsFiles.first);
      }
    }

    debugPrint('[Installer] JS Plugin $pluginId installed successfully');
  }

  /// Install single `.js` script (development mode).
  Future<void> _installSingleScript(File file) async {
    await _pluginManager.loadPlugin(file);
    debugPrint('[Installer] JS Script loaded: ${file.path}');
  }
}
