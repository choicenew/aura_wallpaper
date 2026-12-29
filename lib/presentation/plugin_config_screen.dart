import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/plugin.dart';
import '../../infrastructure/plugin_engine/plugin_manager.dart';
import '../../infrastructure/hetu/hetu_service.dart';
import 'dart:convert';
import '../../data/local/isar_service.dart'; // Provider definition
import 'plugin_web_login_screen.dart'; // Extracted screen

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
  List<dynamic> _schema = []; // Store the full schema

  @override
  void initState() {
    super.initState();
    _initializeConfig();
  }

  Future<void> _initializeConfig() async {
    // [FIX] Always fetch the latest plugin state from DB to avoid staleness
    // This prevents "Empty Config" overwrite when parent widget is outdated
    final repo = ref.read(pluginRepositoryProvider);
    final storedPlugin = await repo.getPlugin(widget.plugin.identifier);

    // Use stored config if available, otherwise widget's (installer flow)
    final initialText =
        storedPlugin?.configJson ?? widget.plugin.configJson ?? '{}';
    _configController = TextEditingController(text: initialText);

    bool shouldReset = true;
    try {
      final json = jsonDecode(initialText);
      shouldReset = json == null || (json is Map && json.isEmpty);
    } catch (_) {}

    // Always load schema for UI hints, but only reset config if empty
    if (mounted) {
      setState(() => _isLoading = true);
      // Pass the *latest* plugin to schema loader?
      // Actually _loadSchemaFromHetu uses widget.plugin just for ID/Type which are constant.
      await _loadSchemaFromHetu(updateConfig: shouldReset);
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadSchemaFromHetu({bool updateConfig = false}) async {
    print('[PluginConfig] Loading config for ${widget.plugin.identifier}');

    // 🎯 尝试�?Hetu 插件加载 schema（使用正确的方式�?
    try {
      final hetuService = ref.read(hetuServiceProvider);
      final moduleId = widget.plugin.identifier;
      final type = widget.plugin.type;

      final uniqueId = DateTime.now().microsecondsSinceEpoch;
      // Determine class name based on Plugin Type (Source or Strategy)
      final className =
          (type == 'STRATEGY' || type == 'strategy') ? 'Strategy' : 'Source';

      final schemaCode = '''
import 'module:$moduleId' as mod_$uniqueId;
var instance_$uniqueId = mod_$uniqueId.$className();
instance_$uniqueId.getConfigSchema();
''';

      print('[PluginConfig] Trying to load schema from Hetu...');
      final schemaResult = await hetuService.eval(schemaCode);

      if (schemaResult is List && schemaResult.isNotEmpty) {
        print('[PluginConfig] �?Schema loaded: ${schemaResult.length} fields');

        setState(() {
          _schema = schemaResult;
        });

        final Map<String, dynamic> defaultConfig = {};
        for (var item in schemaResult) {
          print('[PluginConfig] Processing schema item: $item');
          try {
            // HTStruct from Hetu supports [] operator
            final key = item['key'];
            final defaultValue = item['default'];
            print('[PluginConfig] key=$key, defaultValue=$defaultValue');
            if (key != null) {
              defaultConfig[key] = defaultValue;
              print('[PluginConfig] Added to config: $key = $defaultValue');
            }
          } catch (e) {
            print('[PluginConfig] Failed to process item: $e');
          }
        }

        print('[PluginConfig] Final defaultConfig: $defaultConfig');
        print(
            '[PluginConfig] defaultConfig.isEmpty = ${defaultConfig.isEmpty}');

        if (defaultConfig.isNotEmpty) {
          // Only overwrite config if explicitly requested (e.g. init empty)
          if (updateConfig) {
            final prettyJson =
                const JsonEncoder.withIndent('  ').convert(defaultConfig);
            _configController.text = prettyJson;

            // Auto-save to database
            final configJson = jsonEncode(defaultConfig);
            final updatedPlugin =
                widget.plugin.copyWith(configJson: configJson);
            await ref.read(pluginManagerProvider).updatePlugin(updatedPlugin);

            print('[PluginConfig] �?Config initialized from Schema');
          } else {
            print(
                '[PluginConfig] Schema loaded for UI, keeping existing Config.');
          }
          return; // 成功加载schema
        }
      }
    } catch (e) {
      print('[PluginConfig] ⚠️  Failed to load schema from Hetu: $e');
    }

    // 📋 Fallback: 使用默认配置模板 (Only if updating)
    if (updateConfig) {
      final defaultConfig = _getDefaultConfigTemplate(widget.plugin.type);
      if (defaultConfig.isNotEmpty) {
        final prettyJson =
            const JsonEncoder.withIndent('  ').convert(defaultConfig);
        _configController.text = prettyJson;
      }
    }
  }

  /// 根据插件类型返回默认配置模板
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
        // Validate JSON format
        final jsonConfig = _configController.text;
        print('[PluginConfig] Saving Config: $jsonConfig'); // [DEBUG]

        jsonDecode(jsonConfig); // Throws if invalid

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
    // Try to find a URL in the config
    String? initialUrl;
    try {
      final json = jsonDecode(_configController.text);
      if (json is Map<String, dynamic>) {
        initialUrl = json['base_url'] ?? json['url'] ?? json['login_url'];
      }
    } catch (_) {}

    // [FIX] Use the *current* config from the controller, not the stale widget.plugin
    // This ensures that if the user just loaded the schema (containing interception rules),
    // the WebLoginScreen actually receives those rules.
    final currentConfig = _configController.text;
    final updatedPlugin = widget.plugin.copyWith(configJson: currentConfig);

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WebLoginScreen(
          // Using extracted class
          plugin: updatedPlugin,
          initialUrl: initialUrl,
        ),
      ),
    );

    // Handle Auto-Fill Result
    if (result != null && result is Map) {
      final key = result['key'];
      final value = result['value'];

      if (key != null && value != null) {
        try {
          final jsonMap =
              jsonDecode(_configController.text) as Map<String, dynamic>;
          jsonMap[key] = value.toString();

          // formatting
          final formatted = const JsonEncoder.withIndent('  ').convert(jsonMap);
          _configController.text = formatted;

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('�?Auto-filled "$key" with captured token.')),
            );
          }
        } catch (e) {
          print('Failed to auto-update config: $e');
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
    } catch (_) {
      // If JSON is invalid, silent fail in form mode
    }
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
              await _loadSchemaFromHetu();
              setState(() => _isLoading = false);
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
      jsonMap = jsonDecode(_configController.text);
    } catch (_) {
      return const Center(child: Text("Invalid JSON"));
    }

    // Sort entries based on schema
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
        final schemaItem =
            _schema.firstWhere((s) => s['key'] == key, orElse: () => null);
        final label = schemaItem?['label'] ?? key;
        final type = schemaItem?['type'] ?? 'string';

        // 1. Generic Login Button (Driven by Schema Type)
        if (type == 'login_button') {
          return Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 12.0), // Increased spacing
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

        // 2. Hide Internal Interceptor Config
        if (type == 'interceptor') {
          return const SizedBox.shrink();
        }

        // 2. Hidden Fields -> (REVERTED) Do not hide, allow editing as Text by default
        // if (type == 'hidden') {
        //   return const SizedBox.shrink();
        // }

        // 3. Collections Selector
        if (type == 'collections') {
          return _buildCollectionsSelector(key, value, label);
        }

        // 4. Slider
        if (type == 'slider' && value is num) {
          final double min = (schemaItem?['min'] ?? 0).toDouble();
          final double max = (schemaItem?['max'] ?? 100).toDouble();

          // Value is already 'num' here, so .toDouble() is valid.
          final double val = value.toDouble();
          // Ensure result is double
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
                  }),
              const SizedBox(height: 16),
            ],
          );
        }

        // 3. Time Picker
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

        // 4. Boolean Switch
        if (value is bool || type == 'bool') {
          return SwitchListTile(
            title: Text(label),
            value: value is bool ? value : false,
            onChanged: (val) => setState(() => _updateJsonFromForm(key, val)),
          );
        }

        // 5. Default Text Field
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: TextFormField(
            key: ValueKey(
                value.toString()), // [FIX] Force rebuild on value change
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
      // Using FutureBuilder for Isar query
      return FutureBuilder(
          // Use the Correct Provider from IsarService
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
                    });
              }).toList(),
            );
          });
    });
  }
}
