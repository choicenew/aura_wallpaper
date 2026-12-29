import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../infrastructure/js/js_plugin_executor.dart';
import '../../infrastructure/plugin_engine/plugin_manager.dart';
import 'plugin_web_login_screen.dart';

class PluginConfigScreen extends ConsumerStatefulWidget {
  final PluginEntity plugin;

  const PluginConfigScreen({super.key, required this.plugin});

  @override
  ConsumerState<PluginConfigScreen> createState() => _PluginConfigScreenState();
}

class _PluginConfigScreenState extends ConsumerState<PluginConfigScreen> {
  late TextEditingController _configController;
  final _formKey = GlobalKey<FormState>();
  bool _isJsonMode = false;
  bool _isLoading = false;
  List<Map<String, dynamic>> _schema = [];

  @override
  void initState() {
    super.initState();
    _configController = TextEditingController(text: widget.plugin.configJson ?? '{}');
    _initializeConfig();
  }

  Future<void> _initializeConfig() async {
    final repo = ref.read(pluginRepositoryProvider);
    final storedPlugin = await repo.getPlugin(widget.plugin.identifier);

    final initialText =
        storedPlugin?.configJson ?? widget.plugin.configJson ?? '{}';
    _configController.text = initialText;

    bool shouldReset = true;
    try {
      final json = jsonDecode(initialText);
      shouldReset = json == null || (json is Map && json.isEmpty);
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoading = true);
      await _loadSchemaFromJs(
        plugin: storedPlugin ?? widget.plugin,
        updateConfig: shouldReset,
      );
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadSchemaFromJs({
    PluginEntity? plugin,
    bool updateConfig = false,
  }) async {
    final targetPlugin = plugin ?? widget.plugin;
    debugPrint('[PluginConfig] Loading config for ${targetPlugin.identifier}');

    try {
      final jsExecutor = ref.read(jsSourceExecutorProvider);
      final source = await jsExecutor.ensurePluginPreheated(targetPlugin) ??
          buildPyroSourceFromPlugin(targetPlugin);

      debugPrint('[PluginConfig] Trying to load schema from JS plugin...');
      final schemaResult = await jsExecutor.getConfigSchema(source);

      if (schemaResult.isNotEmpty) {
        debugPrint(
            '[PluginConfig] Schema loaded: ${schemaResult.length} fields');

        if (mounted) {
          setState(() {
            _schema = schemaResult;
          });
        }

        final Map<String, dynamic> defaultConfig = {};
        for (final item in schemaResult) {
          debugPrint('[PluginConfig] Processing schema item: $item');
          final key = item['key']?.toString();
          final defaultValue = item['default'];
          if (key != null) {
            defaultConfig[key] = defaultValue;
            debugPrint('[PluginConfig] Added to config: $key = $defaultValue');
          }
        }

        if (defaultConfig.isNotEmpty) {
          if (updateConfig) {
            final prettyJson =
                const JsonEncoder.withIndent('  ').convert(defaultConfig);
            _configController.text = prettyJson;

            final configJson = jsonEncode(defaultConfig);
            final updatedPlugin =
                targetPlugin.copyWith(configJson: configJson);
            await ref.read(pluginManagerProvider).updatePlugin(updatedPlugin);

            debugPrint('[PluginConfig] Config initialized from Schema');
          } else {
            debugPrint(
                '[PluginConfig] Schema loaded for UI, keeping existing Config.');
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('[PluginConfig] Failed to load schema from JS plugin: $e');
    }

    if (updateConfig) {
      final defaultConfig = _getDefaultConfigTemplate(targetPlugin.type);
      if (defaultConfig.isNotEmpty) {
        final prettyJson =
            const JsonEncoder.withIndent('  ').convert(defaultConfig);
        _configController.text = prettyJson;
      }
    }
  }

  Map<String, dynamic> _getDefaultConfigTemplate(String type) {
    if (type == 'SOURCE') {
      return {
        'base_url': 'https://www.google.com',
        'headers': {'user-agent': 'Mozilla/5.0 ...'}
      };
    }
    return {};
  }

  @override
  void dispose() {
    _configController.dispose();
    super.dispose();
  }

  void _saveConfig() {
    if (_formKey.currentState!.validate()) {
      try {
        final jsonConfig = _configController.text;
        debugPrint('[PluginConfig] Saving Config: $jsonConfig');

        jsonDecode(jsonConfig);

        final updatedPlugin = widget.plugin.copyWith(configJson: jsonConfig);
        ref.read(pluginManagerProvider).updatePlugin(updatedPlugin);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuration saved')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid JSON: $e')),
        );
      }
    }
  }

  void _openWebLogin() async {
    String? initialUrl;
    try {
      final json = jsonDecode(_configController.text);
      if (json is Map<String, dynamic>) {
        initialUrl = json['base_url'] ?? json['url'] ?? json['login_url'];
      }
    } catch (_) {}

    final currentConfig = _configController.text;
    final updatedPlugin = widget.plugin.copyWith(configJson: currentConfig);

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WebLoginScreen(
          plugin: updatedPlugin,
          initialUrl: initialUrl,
        ),
      ),
    );

    if (result != null && result is Map) {
      final key = result['key'];
      final value = result['value'];

      if (key != null && value != null) {
        try {
          final jsonMap =
              jsonDecode(_configController.text) as Map<String, dynamic>;
          jsonMap[key] = value.toString();

          final formatted = const JsonEncoder.withIndent('  ').convert(jsonMap);
          _configController.text = formatted;

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Auto-filled "$key" with captured token.')),
            );
          }
        } catch (e) {
          debugPrint('Failed to auto-update config: $e');
        }
      }
    }
  }

  void _updateJsonFromForm(String key, dynamic value) {
    try {
      final text = _configController.text;
      final json = jsonDecode(text) as Map<String, dynamic>;
      json[key] = value;
      final newText = const JsonEncoder.withIndent('  ').convert(json);
      _configController.text = newText;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('${widget.plugin.name} Config'),
        actions: [
          IconButton(
            icon: Icon(_isJsonMode ? Icons.view_quilt : Icons.code),
            tooltip: _isJsonMode ? 'Switch to Form' : 'Switch to JSON',
            onPressed: () {
              setState(() {
                _isJsonMode = !_isJsonMode;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.public),
            tooltip: 'Open Web Login',
            onPressed: _openWebLogin,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload Schema',
            onPressed: () async {
              setState(() => _isLoading = true);
              await _loadSchemaFromJs();
              if (mounted) {
                setState(() => _isLoading = false);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveConfig,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isJsonMode ? "Edit JSON" : "Settings (Form Mode)",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isJsonMode
                          ? "Modify API keys, endpoints manually."
                          : "Fill in the fields below. Switch to Code mode for advanced edit.",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _isJsonMode
                          ? _buildJsonEditor()
                          : _buildVisualEditor(),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildJsonEditor() {
    return TextFormField(
      controller: _configController,
      maxLines: null,
      expands: true,
      style: const TextStyle(fontFamily: 'Monospace'),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Enter JSON';
        try {
          jsonDecode(value);
        } catch (e) {
          return 'Invalid JSON';
        }
        return null;
      },
    );
  }

  Widget _buildVisualEditor() {
    Map<String, dynamic> jsonMap = {};
    try {
      jsonMap = Map<String, dynamic>.from(
        jsonDecode(_configController.text) as Map,
      );
    } catch (_) {
      return const Center(child: Text("Invalid JSON"));
    }

    var entries = jsonMap.entries.toList();
    if (_schema.isNotEmpty) {
      entries.sort((a, b) {
        final idxA = _schema.indexWhere((s) => s['key'] == a.key);
        final idxB = _schema.indexWhere((s) => s['key'] == b.key);
        if (idxA == -1 && idxB == -1) return a.key.compareTo(b.key);
        if (idxA == -1) return 1;
        if (idxB == -1) return -1;
        return idxA.compareTo(idxB);
      });
    }

    return ListView(
      children: entries.map((entry) {
        final key = entry.key;
        final value = entry.value;
        Map<String, dynamic>? schemaItem;
        for (final s in _schema) {
          if (s['key'] == key) {
            schemaItem = s;
            break;
          }
        }
        final label = schemaItem?['label']?.toString() ?? key;
        final type = schemaItem?['type']?.toString() ?? 'string';

        if (type == 'login_button') {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _openWebLogin,
                icon: const Icon(Icons.login),
                label: const Text('Login / Open Web'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor:
                      Theme.of(context).colorScheme.onPrimaryContainer,
                  elevation: 2,
                ),
              ),
            ),
          );
        }

        if (type == 'interceptor') {
          return const SizedBox.shrink();
        }

        if (type == 'collections') {
          return _buildCollectionsSelector(key, value, label);
        }

        if (type == 'slider' && value is num) {
          final double min = ((schemaItem?['min'] as num?) ?? 0).toDouble();
          final double max = ((schemaItem?['max'] as num?) ?? 100).toDouble();
          final double val = value.toDouble();
          final double clampedVal = val.clamp(min, max).toDouble();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$label: ${value.toStringAsFixed(1)}'),
              Slider(
                value: clampedVal,
                min: min,
                max: max,
                divisions: (max - min).toInt(),
                label: value.toString(),
                onChanged: (val) {
                  setState(() => _updateJsonFromForm(key, val));
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        }

        if (type == 'time') {
          return ListTile(
            title: Text(label),
            subtitle: Text(value.toString()),
            trailing: const Icon(Icons.access_time),
            onTap: () async {
              final parts = value.toString().split(':');
              final initialTime = parts.length == 2
                  ? TimeOfDay(
                      hour: int.parse(parts[0]), minute: int.parse(parts[1]))
                  : TimeOfDay.now();

              final picked = await showTimePicker(
                  context: context, initialTime: initialTime);
              if (picked != null) {
                final fmt =
                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                setState(() => _updateJsonFromForm(key, fmt));
              }
            },
          );
        }

        if (value is bool || type == 'bool') {
          return SwitchListTile(
            title: Text(label),
            value: value is bool ? value : false,
            onChanged: (val) => setState(() => _updateJsonFromForm(key, val)),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: TextFormField(
            key: ValueKey(value.toString()),
            initialValue: value.toString(),
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              helperText: value is num ? "Number" : null,
            ),
            onChanged: (val) {
              if (value is num) {
                _updateJsonFromForm(key, num.tryParse(val) ?? val);
              } else {
                _updateJsonFromForm(key, val);
              }
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCollectionsSelector(
      String key, dynamic currentValue, String label) {
    return Consumer(builder: (context, ref, _) {
      return FutureBuilder(
        future: ref.read(collectionRepositoryProvider).getAllCollections(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }

          final collections = snapshot.data as List<dynamic>? ?? [];
          final selectedIds = (currentValue is List)
              ? currentValue.map((e) => e.toString()).toList()
              : <String>[];

          return ExpansionTile(
            title: Text(label),
            subtitle: Text('${selectedIds.length} collections selected'),
            children: collections.map((col) {
              final isSelected = selectedIds.contains(col.id);
              return CheckboxListTile(
                title: Text(col.name),
                value: isSelected,
                onChanged: (checked) {
                  if (checked == true) {
                    selectedIds.add(col.id);
                  } else {
                    selectedIds.remove(col.id);
                  }
                  setState(() => _updateJsonFromForm(key, selectedIds));
                },
              );
            }).toList(),
          );
        },
      );
    });
  }
}
