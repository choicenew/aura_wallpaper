import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/plugin.dart';
import 'package:aura_wallpaper/infrastructure/hetu/hetu_service.dart';
import '../../data/local/isar_service.dart';
import '../plugin_config_screen.dart';

class PluginSettingsScreen extends ConsumerStatefulWidget {
  final PluginEntity plugin;

  const PluginSettingsScreen({super.key, required this.plugin});

  @override
  ConsumerState<PluginSettingsScreen> createState() =>
      _PluginSettingsScreenState();
}

class _PluginSettingsScreenState extends ConsumerState<PluginSettingsScreen> {
  List<dynamic>? _schema;
  Map<String, dynamic> _config = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchema();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    if (widget.plugin.configJson != null) {
      try {
        _config = jsonDecode(widget.plugin.configJson!);
      } catch (e) {
        print('Error parsing config: $e');
      }
    }
  }

  Future<void> _loadSchema() async {
    try {
      final schema = await ref
          .read(hetuServiceProvider)
          .getPluginConfigSchema(widget.plugin.identifier);

      setState(() {
        _schema = schema;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading schema: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveConfig() async {
    final updatedPlugin = widget.plugin.copyWith(
      configJson: jsonEncode(_config),
    );
    await ref
        .read(pluginRepositoryProvider)
        .updatePluginConfig(updatedPlugin.identifier, _config);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuration saved')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Configure ${widget.plugin.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.code), // Raw JSON edit
            tooltip: "Edit Raw Config",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PluginConfigScreen(plugin: widget.plugin),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveConfig,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _schema == null || _schema!.isEmpty
              ? const Center(child: Text('No configuration available'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _schema!.length,
                  itemBuilder: (context, index) {
                    final field = _schema![index];
                    return _buildField(field);
                  },
                ),
    );
  }

  Widget _buildField(Map<String, dynamic> field) {
    final key = field['key'] as String;
    final type = field['type'] as String;
    final label = field['label'] as String?;
    final hint = field['hint'] as String?;

    switch (type) {
      case 'text':
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextFormField(
            initialValue: _config[key] as String?,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              _config[key] = value;
            },
          ),
        );
      case 'select':
        final options = (field['options'] as List).cast<String>();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
            value: _config[key] as String? ?? field['default'] as String?,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
            items: options.map((opt) {
              return DropdownMenuItem(value: opt, child: Text(opt));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _config[key] = value;
              });
            },
          ),
        );
      case 'action':
        final actionName = field['actionName'] as String;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ElevatedButton(
            onPressed: () async {
              // Execute action via Hetu
              // We need to load the script first (already loaded in _loadSchema technically but evaled globally)
              // We should invoke the method on the instance
              // This requires HetuService to support invoking method on instance created from code
              // For now, assume global function or static method
              // TODO: Implement action execution
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Action execution not implemented yet')),
              );
            },
            child: Text(label ?? 'Action'),
          ),
        );
      case 'hidden':
        return const SizedBox.shrink();
      default:
        return ListTile(
          title: Text('Unknown field type: $type'),
        );
    }
  }
}
