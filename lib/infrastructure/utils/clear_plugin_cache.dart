import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;

/// 清除插件缓存并重�?Bootstrap
///
/// 使用方法�?
/// 1. �?main.dart �?main() 函数中调用这个函�?
/// 2. 运行应用一�?
/// 3. 注释掉调用，重新运行
Future<void> clearPluginCacheAndReset() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🧹 [ClearCache] Starting plugin cache cleanup...');

  try {
    // 1. 清除 SharedPreferences 中的 bootstrap 标记
    final prefs = await SharedPreferences.getInstance();
    final bootstrapKeys =
        prefs.getKeys().where((key) => key.startsWith('bootstrapped')).toList();

    for (final key in bootstrapKeys) {
      await prefs.remove(key);
      print('�?[ClearCache] Removed SharedPreference key: $key');
    }

    // 2. 删除插件目录下的所有文�?
    final dir = await getApplicationDocumentsDirectory();
    final pluginDir = Directory(p.join(dir.path, 'plugins'));

    if (await pluginDir.exists()) {
      final files = pluginDir.listSync();
      print('📂 [ClearCache] Found ${files.length} files in plugin directory');

      for (final file in files) {
        if (file is File && file.path.endsWith('.ht')) {
          await file.delete();
          print('🗑�? [ClearCache] Deleted: ${p.basename(file.path)}');
        }
      }
    } else {
      print('⚠️  [ClearCache] Plugin directory does not exist yet');
    }

    print('�?[ClearCache] Cache cleanup complete!');
    print('📝 [ClearCache] Next app restart will re-copy plugins from assets');
  } catch (e, stack) {
    print('�?[ClearCache] Error during cleanup: $e');
    print(stack);
  }
}
