import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import '../plugin_engine/plugin_manager.dart';

/// Plugin installer - handles GitHub URLs, ZIP files, and local .ht files
class PluginInstaller {
  final PluginManager _pluginManager;

  PluginInstaller(this._pluginManager);

  /// Install from URL (supports GitHub repo auto-conversion)
  Future<void> installFromUrl(String inputUrl) async {
    String targetUrl = inputUrl;

    // GitHub smart conversion
    if (inputUrl.contains('github.com') && !inputUrl.endsWith('.zip')) {
      if (targetUrl.endsWith('/')) {
        targetUrl = targetUrl.substring(0, targetUrl.length - 1);
      }
      targetUrl = "$targetUrl/archive/refs/heads/main.zip";
      print("[Installer] Auto-converted to GitHub archive: $targetUrl");
    }

    // Download
    print("[Installer] Downloading: $targetUrl");
    final response = await http.get(Uri.parse(targetUrl));
    if (response.statusCode != 200) {
      throw Exception("Download failed: ${response.statusCode}");
    }

    // Save as temp file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_plugin.zip');
    await tempFile.writeAsBytes(response.bodyBytes);

    // Install from ZIP
    await _installFromZipFile(tempFile);
  }

  /// Install from local file picker (ZIP or .ht)
  Future<void> installFromLocalPicker() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'ht'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      String ext = p.extension(file.path);

      if (ext == '.zip') {
        await _installFromZipFile(file);
      } else if (ext == '.ht') {
        await _installSingleScript(file);
      }
    }
  }

  /// Install from ZIP file (with manifest.json)
  Future<void> _installFromZipFile(File zipFile) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    // Find manifest.json
    ArchiveFile? manifestFile;
    for (final file in archive) {
      if (file.name.endsWith('manifest.json')) {
        manifestFile = file;
        break;
      }
    }

    if (manifestFile == null) {
      throw Exception("Invalid plugin package: manifest.json not found");
    }

    // Parse manifest
    final manifestContent = utf8.decode(manifestFile.content as List<int>);
    final manifest = jsonDecode(manifestContent);
    final String pluginId = manifest['id'];
    final String type = manifest['type']; // 'SOURCE' or 'STRATEGY'

    // Install directory
    final appDocDir = await getApplicationDocumentsDirectory();
    final installDir = Directory('${appDocDir.path}/plugins/$pluginId');
    if (await installDir.exists()) {
      await installDir.delete(recursive: true);
    }
    await installDir.create(recursive: true);

    // Extract all files
    for (final file in archive) {
      if (file.isFile) {
        // Remove GitHub top-level folder prefix if exists
        final cleanName = file.name.split('/').last;
        if (cleanName.isEmpty) continue;

        final data = file.content as List<int>;
        File('${installDir.path}/$cleanName')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data);
      }
    }

    // Find main .ht file and load it
    final htFiles = installDir
        .listSync()
        .where((f) => f is File && f.path.endsWith('.ht'))
        .cast<File>()
        .toList();

    if (htFiles.isNotEmpty) {
      await _pluginManager.loadPlugin(htFiles.first);
    }

    print("[Installer] âœ?Plugin $pluginId installed successfully");
  }

  /// Install single .ht script (development mode)
  Future<void> _installSingleScript(File file) async {
    await _pluginManager.loadPlugin(file);
    print("[Installer] âœ?Script loaded: ${file.path}");
  }
}
