import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/plugin.dart';
import '../domain/entities/wallpaper.dart';
import '../infrastructure/search/search_service.dart';
import '../infrastructure/translation/translation_service.dart';
import '../presentation/author/wallpaper_grid_item.dart';

// [NEW] Language list structure requested by user
final List<Map<String, dynamic>> _kLanguages = [
  {'name': 'Default (Device Locale)', 'code': null},
  {'name': '中文简�?(中国)', 'code': const Locale('zh', 'CN')},
  {'name': '中文 (简�?', 'code': const Locale('zh')},
  {'name': 'English', 'code': const Locale('en')},
  {'name': '繁體中文 (台湾)', 'code': const Locale('zh', 'TW')},
  {'name': '繁體中文 (香港)', 'code': const Locale('zh', 'HK')},
  {'name': '繁體中文 (澳门)', 'code': const Locale('zh', 'MO')},
  {'name': '日本�?, 'code': const Locale('ja', 'JP')},
  {'name': 'العربية', 'code': const Locale('ar')},
  {'name': 'Bahasa Malaysia', 'code': const Locale('ms', 'MY')},
  {'name': 'Bahasa Indonesia', 'code': const Locale('id', 'ID')},
  {'name': 'Dansk', 'code': const Locale('da', 'DK')},
  {'name': 'Deutsch', 'code': const Locale('de')},
  {'name': 'English (UK)', 'code': const Locale('en', 'GB')},
  {'name': 'English (US)', 'code': const Locale('en', 'US')},
  {'name': 'Español', 'code': const Locale('es')},
  {'name': 'Français', 'code': const Locale('fr')},
  {'name': 'Italiano', 'code': const Locale('it')},
  {'name': 'Nederlands', 'code': const Locale('nl', 'NL')},
  {'name': 'Polski', 'code': const Locale('pl', 'PL')},
  {'name': 'Português', 'code': const Locale('pt')},
  {'name': 'Русский', 'code': const Locale('ru', 'RU')},
  {'name': 'Svenska', 'code': const Locale('sv', 'SE')},
  {'name': 'Türkçe', 'code': const Locale('tr', 'TR')},
  {'name': 'Korean', 'code': const Locale('ko')},
];

class PluginTestPage extends ConsumerStatefulWidget {
  final PluginEntity plugin;

  const PluginTestPage({super.key, required this.plugin});

  @override
  ConsumerState<PluginTestPage> createState() => _PluginTestPageState();
}

class _PluginTestPageState extends ConsumerState<PluginTestPage> {
  final _queryController = TextEditingController();
  final _pageController = TextEditingController(text: '1');

  bool _isLoading = false;
  String? _simulateLocale;
  String? _translatedPreview;
  Map<int, String> _titleTranslations = {};
  dynamic _result;
  List<WallpaperEntity> _resultEntities = [];
  String? _error;
  List<String> _logs = [];

  @override
  void dispose() {
    _queryController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _runTest() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _resultEntities = []; // Reset entities
      _error = null;
      _translatedPreview = null; // [NEW] Reset
      _titleTranslations.clear(); // [NEW] Reset
      _logs.add(
          '🚀 Starting test for: ${widget.plugin.name} (ID: ${widget.plugin.identifier})');
    });

    try {
      final query = _queryController.text;
      final page = int.tryParse(_pageController.text) ?? 1;

      setState(() {
        _logs.add('👉 Executing search(query: "$query", page: $page)');
      });

      String finalQuery = query;

      // [NEW] Query Translation Logic
      // Translate query to Plugin's DEFAULT LANGUAGE if simulateLocale is set.
      String targetTranslationLang = widget.plugin.defaultLanguage ?? 'en';

      if (widget.plugin.defaultLanguage == null &&
          widget.plugin.supportedLanguages != null &&
          widget.plugin.supportedLanguages!.isNotEmpty) {
        targetTranslationLang = widget.plugin.supportedLanguages!.first;
      }

      if (_simulateLocale != null && query.isNotEmpty) {
        try {
          final translationService = ref.read(translationServiceProvider);
          // Translate FROM detected lang TO English (Plugin Language)
          final translated = await translationService.translate(query,
              targetLang: targetTranslationLang);

          finalQuery = translated;

          if (mounted) {
            setState(() {
              _translatedPreview =
                  '$query -> $translated ($targetTranslationLang)';
            });
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _translatedPreview = 'Error: $e';
            });
          }
        }
      }

      final searchService = ref.read(searchServiceProvider);

      await runZoned(
        () async {
          final entities = await searchService.search(
            widget.plugin.identifier,
            finalQuery,
            page,
            // 'simulate_locale': _simulateLocale, // Future support
          );

          if (mounted) {
            setState(() {
              _resultEntities = entities;
              _result = entities.map((e) => e.toJson()).toList();
              _logs.add(
                  '�?Execution successful via SearchService. Got ${entities.length} entities.');
            });

            if (entities.isNotEmpty) {
              _translateEntities(entities);
            }
          }
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) {
            parent.print(zone, line);
            if (mounted) {
              setState(() {
                _logs.add(line);
              });
            }
          },
        ),
      );
    } catch (e, stack) {
      setState(() {
        _error = e.toString();
        _logs.add('�?Error: $e');
        _logs.add('Stack trace: $stack');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _translateEntities(List<WallpaperEntity> items) async {
    final translationService = ref.read(translationServiceProvider);
    final targetLang = _simulateLocale ?? 'en';

    print(
        '🔄 [PluginTestPage] Starting Result Translation for ${items.length} items. Target: $targetLang');

    if (mounted) {
      setState(() {
        _logs.add('🔄 Starting Result Translation... Target: $targetLang');
      });
    }

    final maxItems = items.length > 10 ? 10 : items.length;

    for (int i = 0; i < maxItems; i++) {
      final item = items[i];

      // 1. Translate Title
      if (item.title != null && item.title!.isNotEmpty) {
        try {
          final translatedTitle = await translationService.translate(
            item.title!,
            targetLang: targetLang,
          );
          if (mounted) {
            setState(() {
              if (!_titleTranslations.containsKey(i)) {
                _titleTranslations[i] = ""; // Init
              }
              _titleTranslations[i] = translatedTitle;
            });
          }
        } catch (e) {
          print('⚠️ Title translation failed: $e');
        }
      }

      // 2. Translate Tags
      if (item.tags != null && item.tags!.isNotEmpty) {
        final tagString = item.tags!.join(', ');

        if (tagString.isNotEmpty) {
          try {
            final translatedTags = await translationService.translate(
              tagString,
              targetLang: targetLang,
            );
            if (mounted) {
              setState(() {
                final currentTitle = _titleTranslations[i] ?? "";
                if (currentTitle.isNotEmpty) {
                  _titleTranslations[i] = "$currentTitle\n🏷�?$translatedTags";
                } else {
                  _titleTranslations[i] = "🏷�?$translatedTags";
                }
              });
            }
          } catch (e) {
            print('⚠️ Tag translation failed: $e');
          }
        }
      }
    }

    print('�?[PluginTestPage] Translation loop finished.');
    if (mounted) {
      setState(() {
        _logs.add('�?Result Translation Complete. Processed $maxItems items.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test: ${widget.plugin.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear Logs',
            onPressed: () {
              setState(() {
                _logs.clear();
                _result = null;
                _resultEntities = [];
                _error = null;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Input Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Search Parameters',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _queryController,
                            decoration: const InputDecoration(
                              labelText: 'Query',
                              border: OutlineInputBorder(),
                              hintText: 'Enter search term or leave empty',
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _pageController,
                            decoration: const InputDecoration(
                              labelText: 'Page',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _simulateLocale,
                      decoration: const InputDecoration(
                        labelText: 'Simulate System Locale',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.language),
                      ),
                      items: _kLanguages
                          .map((lang) {
                            final name = lang['name'] as String;
                            final locale = lang['code'] as Locale?;
                            final value = locale?.languageCode;

                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                  '$name ${locale != null ? "(${locale.languageCode})" : ""}'),
                            );
                          })
                          .toSet()
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _simulateLocale = val;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_translatedPreview != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: SelectableText(
                            'Query Translation: $_translatedPreview',
                            style: TextStyle(
                                color: Colors.green.shade900,
                                fontWeight: FontWeight.bold)),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _runTest,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.play_arrow),
                        label:
                            Text(_isLoading ? 'Running...' : 'Run Search Test'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Output Section
          Expanded(
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Result (JSON)'),
                      Tab(text: 'Images'),
                      Tab(text: 'Logs'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildJsonView(),
                        _buildImagesView(),
                        _buildLogsView(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesView() {
    if (_resultEntities.isEmpty) {
      return const Center(
          child: Text('No results yet or no entities parsed.',
              style: TextStyle(color: Colors.grey)));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 16,
        childAspectRatio: 0.55,
      ),
      itemCount: _resultEntities.length,
      itemBuilder: (context, index) {
        final entity = _resultEntities[index];
        final translatedTitle = _titleTranslations[index];

        return Column(
          children: [
            // [FIX] Use Standard WallpaperGridItem
            Expanded(
              child: WallpaperGridItem(
                wallpaper: entity,
                onTap: () {
                  print(
                      '[PluginTestPage] Tapped ${entity.title}, Headers: ${entity.httpHeaders}');
                },
              ),
            ),

            if (translatedTitle != null)
              Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  color: Colors.green.withOpacity(0.1),
                  child: Text(
                    translatedTitle,
                    style: TextStyle(
                        fontSize: 10,
                        color: Colors.green[800],
                        fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ))
          ],
        );
      },
    );
  }

  Widget _buildJsonView() {
    if (_error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        color: Colors.red.shade50,
        child: SingleChildScrollView(
          child: Text(
            _error!,
            style:
                TextStyle(color: Colors.red.shade900, fontFamily: 'monospace'),
          ),
        ),
      );
    }

    if (_result == null) {
      return const Center(
        child: Text('No results yet. Run a test to see output.',
            style: TextStyle(color: Colors.grey)),
      );
    }

    String jsonStr;
    try {
      const encoder = JsonEncoder.withIndent('  ');
      jsonStr = encoder.convert(_result);
    } catch (e) {
      jsonStr =
          'Error converting result to JSON: $e\n\nOriginal result: $_result';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        jsonStr,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      ),
    );
  }

  Widget _buildLogsView() {
    if (_logs.isEmpty) {
      return const Center(
          child: Text('No logs.', style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _logs.length,
      itemBuilder: (context, index) {
        final log = _logs[index];
        final isError = log.startsWith('�?);
        final isOrchestration = log.startsWith('👉') || log.startsWith('🚀');

        return Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isError
                ? Colors.red.shade50
                : (isOrchestration
                    ? Colors.blue.shade50
                    : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isError
                  ? Colors.red.shade200
                  : (isOrchestration
                      ? Colors.blue.shade200
                      : Colors.grey.shade300),
            ),
          ),
          child: SelectableText(
            log,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: isError ? Colors.red.shade900 : Colors.black87,
            ),
          ),
        );
      },
    );
  }
}
