import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../infrastructure/js/js_plugin_executor.dart';
import '../plugin_config_screen.dart';

class PluginSettingsScreen extends ConsumerStatefulWidget {
  final PluginEntity plugin;

  const PluginSettingsScreen({super.key, required this.plugin});

  @override
  ConsumerState<PluginSettingsScreen> createState() =>
      _PluginSettingsScreenState();
}

class _PluginSettingsScreenState extends ConsumerState<PluginSettingsScreen> {
  List<Map<String, dynamic>>? _schema;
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
        _config = Map<String, dynamic>.from(
          jsonDecode(widget.plugin.configJson!) as Map,
        );
      } catch (e) {
        debugPrint('[PluginSettings] Error parsing config: $e');
      }
    }
  }

  Future<void> _loadSchema() async {
    try {
      final jsExecutor = ref.read(jsSourceExecutorProvider);
      final source = await jsExecutor.ensurePluginPreheated(widget.plugin) ??
          buildPyroSourceFromPlugin(widget.plugin);
      final schema = await jsExecutor.getConfigSchema(source);

      if (mounted) {
        setState(() {
          _schema = schema;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[PluginSettings] Error loading schema: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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

  Future<void> _runAction(String actionName) async {
    try {
      final jsExecutor = ref.read(jsSourceExecutorProvider);
      final source = await jsExecutor.ensurePluginPreheated(widget.plugin) ??
          buildPyroSourceFromPlugin(widget.plugin);
      final result =
          await jsExecutor.invokePluginFunction(source, actionName, [_config]);

      if (!mounted) return;
      final message = result == null
          ? 'Action "$actionName" completed'
          : 'Action "$actionName": $result';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      debugPrint('[PluginSettings] Action "$actionName" failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Configure ${widget.plugin.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.code),
            tooltip: 'Edit Raw Config',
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
    final key = field['key']?.toString() ?? '';
    final type = field['type']?.toString() ?? '';
    final label = field['label']?.toString();
    final hint = field['hint']?.toString();

    switch (type) {
      case 'text':
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextFormField(
            initialValue: _config[key]?.toString(),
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
        final options = (field['options'] as List? ?? const [])
            .map((e) => e.toString())
            .toList();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
            initialValue:
                _config[key]?.toString() ?? field['default']?.toString(),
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
        final actionName = field['actionName']?.toString() ?? '';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ElevatedButton(
            onPressed: actionName.isEmpty ? null : () => _runAction(actionName),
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
