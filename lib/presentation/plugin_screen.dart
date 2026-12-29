import 'dart:io';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/isar_service.dart';
import '../domain/entities/plugin.dart';
import '../domain/repository/plugin_repository.dart';
import 'plugin_config_screen.dart';
import 'plugin_test_page.dart';

class PluginScreen extends ConsumerStatefulWidget {
  const PluginScreen({super.key});

  @override
  ConsumerState<PluginScreen> createState() => _PluginScreenState();
}

class _PluginScreenState extends ConsumerState<PluginScreen> {
  @override
  Widget build(BuildContext context) {
    final pluginRepository = ref.watch(pluginRepositoryProvider);
    final pluginManager = ref.watch(pluginManagerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plugins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addPlugin(context, pluginManager),
          ),
        ],
      ),
      body: FutureBuilder<List<PluginEntity>>(
        future: pluginRepository.getAllPlugins(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final plugins = snapshot.data ?? [];
          if (plugins.isEmpty) {
            return const Center(child: Text('No plugins installed'));
          }
          return ListView.builder(
            itemCount: plugins.length,
            itemBuilder: (context, index) {
              final plugin = plugins[index];
              return ListTile(
                leading: _buildIcon(context, plugin.icon),
                title: Text(plugin.name),
                subtitle: Text(plugin.description ?? 'No description'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Settings button
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PluginConfigScreen(plugin: plugin),
                          ),
                        );
                      },
                    ),
                    // Test button [NEW]
                    if (plugin.type != 'Strategy' &&
                        !plugin.type.toLowerCase().contains('strategy'))
                      IconButton(
                        icon: const Icon(Icons.science_outlined),
                        tooltip: 'Test Plugin',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PluginTestPage(plugin: plugin),
                            ),
                          );
                        },
                      ),
                    Switch(
                      value: plugin.isEnabled,
                      onChanged: (value) => _togglePlugin(
                          pluginRepository, plugin.identifier, value),
                    ),
                  ],
                ),
                onLongPress: () =>
                    _deletePlugin(pluginRepository, plugin.identifier),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _togglePlugin(
      PluginRepository repo, String identifier, bool value) async {
    final plugin = await repo.getPlugin(identifier);
    if (plugin != null) {
      plugin.isEnabled = value;
      await repo.savePlugin(plugin);
      setState(() {}); // Refresh UI
    }
  }

  Future<void> _addPlugin(BuildContext context, PluginManager manager) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['ht'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        await manager.loadPlugin(file);
        setState(() {}); // Refresh list
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plugin installed successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to install plugin: $e')),
        );
      }
    }
  }

  Future<void> _deletePlugin(PluginRepository repo, String identifier) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Plugin'),
        content: const Text('Are you sure you want to delete this plugin?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirm == true) {
      await repo.deletePlugin(identifier);
      setState(() {});
    }
  }

  Widget _buildIcon(BuildContext context, String? iconUrl) {
    if (iconUrl != null && iconUrl.isNotEmpty) {
      if (iconUrl.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            iconUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.extension),
          ),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            iconUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.extension),
          ),
        );
      }
    }
    return const Icon(Icons.extension);
  }
}
