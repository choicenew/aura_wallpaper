import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import '../../domain/entities/collection.dart';
import '../../domain/entities/wallpaper.dart';
import '../../data/local/isar_service.dart';
import 'config_provider.dart';

class AutoChangeSettingsPage extends ConsumerStatefulWidget {
  const AutoChangeSettingsPage({super.key});

  @override
  ConsumerState<AutoChangeSettingsPage> createState() =>
      _AutoChangeSettingsPageState();
}

class _AutoChangeSettingsPageState
    extends ConsumerState<AutoChangeSettingsPage> {
  List<CollectionEntity> _collections = [];

  @override
  void initState() {
    super.initState();
    _loadCollections();
  }

  Future<void> _loadCollections() async {
    final repo = ref.read(collectionRepositoryProvider);
    final collections = await repo.getAllCollections();
    if (mounted) {
      setState(() {
        _collections = collections;
      });
    }
  }

  Future<void> _importLocalCollection(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      final nameController = TextEditingController();
      if (!context.mounted) return;
      final name = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Name Local Collection'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: "My Local Photos"),
            autofocus: true,
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(context, nameController.text),
                child: const Text('Create')),
          ],
        ),
      );

      if (name != null && name.isNotEmpty) {
        final appDir = await getApplicationDocumentsDirectory();
        final localDir = Directory('${appDir.path}/local_collections/$name');
        if (!await localDir.exists()) {
          await localDir.create(recursive: true);
        }

        List<WallpaperEntity> newWallpapers = [];
        for (var image in images) {
          final file = File(image.path);
          final fileName = path.basename(image.path);
          final newPath = '${localDir.path}/$fileName';
          await file.copy(newPath);

          final wp = WallpaperEntity(
            url: newPath,
            timestamp: DateTime.now(),
            sourceName: 'Local Import',
            localPath: newPath,
            isFavorite: false,
            // Assuming default type is fine, or set it if needed
          );
          newWallpapers.add(wp);
        }

        final isar = ref.read(isarInstanceProvider);
        await isar.writeTxn(() async {
          for (var wp in newWallpapers) {
            await ref.read(wallpaperRepositoryProvider).saveWallpaper(wp);
          }
        });

        final newCollection = CollectionEntity(
          id: const Uuid().v4(),
          name: name,
          wallpaperUrls: newWallpapers.map((e) => e.url).toList(),
          createdAt: DateTime.now(),
        );

        await ref
            .read(collectionRepositoryProvider)
            .createCollection(newCollection);

        _loadCollections();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Local Collection Created!")));
        }
      }
    }
  }

  void _createNewCollection(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Collection'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: "Collection Name"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final newCollection = CollectionEntity(
                    id: const Uuid().v4(),
                    name: nameController.text,
                    wallpaperUrls: [],
                    createdAt: DateTime.now(),
                  );
                  await ref
                      .read(collectionRepositoryProvider)
                      .createCollection(newCollection);
                  if (context.mounted) Navigator.pop(context);
                  _loadCollections();
                }
              },
              child: const Text('Create')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto-Change Wallpaper'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader(context, 'General Settings'),
          SwitchListTile(
            title: const Text('Separate Home & Lock Screen'),
            subtitle: const Text(
                'Configure different wallpapers for home and lock screens'),
            value: config.separateHomeLock,
            onChanged: (val) => notifier.setSeparateHomeLock(val),
          ),
          if (!config.separateHomeLock) ...[
            ListTile(
              title: const Text('Wallpaper Source'),
              subtitle: Text(_getSourceLabel(config.homeWallpaperSource)),
              trailing: DropdownButton<String>(
                value: config.homeWallpaperSource,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    notifier.setHomeWallpaperSource(newValue);
                    notifier.setLockWallpaperSource(newValue);
                  }
                },
                items: <String>['collections', 'favorites', 'all', 'random']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(_getSourceLabel(value)),
                  );
                }).toList(),
              ),
            ),
          ],
          const Divider(height: 32),
          if (config.separateHomeLock) ...[
            _buildSectionHeader(context, 'Home Screen'),
            SwitchListTile(
              title: const Text('Enable Auto-Change for Home'),
              value: config.enableAutoChangeHome,
              onChanged: (value) => notifier.setAutoChangeHome(value),
            ),
            if (config.enableAutoChangeHome) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    const Text('Source:',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: config.homeWallpaperSource,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          notifier.setHomeWallpaperSource(newValue);
                        }
                      },
                      items: <String>[
                        'collections',
                        'favorites',
                        'all',
                        'random'
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(_getSourceLabel(value)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              if (config.homeWallpaperSource == 'collections')
                _buildCollectionSelector(
                  context,
                  'Select Collections for Home',
                  config.homeCollectionIds,
                  (ids) => notifier.setHomeCollectionIds(ids),
                ),
            ],
            const Divider(height: 32),
            _buildSectionHeader(context, 'Lock Screen'),
            SwitchListTile(
              title: const Text('Enable Auto-Change for Lock'),
              value: config.enableAutoChangeLock,
              onChanged: (value) => notifier.setAutoChangeLock(value),
            ),
            if (config.enableAutoChangeLock) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    const Text('Source:',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: config.lockWallpaperSource,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          notifier.setLockWallpaperSource(newValue);
                        }
                      },
                      items: <String>[
                        'collections',
                        'favorites',
                        'all',
                        'random'
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(_getSourceLabel(value)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              if (config.lockWallpaperSource == 'collections')
                _buildCollectionSelector(
                  context,
                  'Select Collections for Lock',
                  config.lockCollectionIds,
                  (ids) => notifier.setLockCollectionIds(ids),
                ),
            ],
          ] else ...[
            _buildSectionHeader(context, 'Wallpaper Configuration'),
            SwitchListTile(
              title: const Text('Enable Auto-Change'),
              value: config.enableAutoChangeHome,
              onChanged: (value) {
                notifier.setAutoChangeHome(value);
                notifier.setAutoChangeLock(value);
              },
            ),
            if (config.enableAutoChangeHome &&
                config.homeWallpaperSource == 'collections')
              _buildCollectionSelector(
                context,
                'Select Collections',
                config.homeCollectionIds,
                (ids) {
                  notifier.setHomeCollectionIds(ids);
                  notifier.setLockCollectionIds(ids);
                },
              ),
          ],
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Wallpapers will be changed every ${config.refreshIntervalMinutes} minutes based on your "System -> Calibration" settings.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildCollectionSelector(
    BuildContext context,
    String title,
    List<String> selectedIds,
    Function(List<String>) onUpdate,
  ) {
    if (_collections.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          ListTile(
            title: const Text('No collections found'),
            subtitle: const Text('Create a collection to get started.'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                    onPressed: () => _importLocalCollection(context),
                    child: const Text("Import")),
                TextButton(
                    onPressed: () => _createNewCollection(context),
                    child: const Text("Create")),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_photo_alternate, size: 20),
                    tooltip: "Import Local",
                    onPressed: () => _importLocalCollection(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.create_new_folder, size: 20),
                    tooltip: "New Collection",
                    onPressed: () => _createNewCollection(context),
                  ),
                ],
              )
            ],
          ),
        ),
        if (selectedIds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text("Smart Choice (Default managed by App)",
                style: TextStyle(
                    color: Theme.of(context).disabledColor,
                    fontSize: 12,
                    fontStyle: FontStyle.italic)),
          ),
        ..._collections.map((collection) {
          final isSelected = selectedIds.contains(collection.id);
          return CheckboxListTile(
            title: Text(collection.name),
            subtitle: Text("${collection.wallpaperUrls.length} items"),
            value: isSelected,
            onChanged: (bool? value) {
              final newIds = List<String>.from(selectedIds);
              if (value == true) {
                newIds.add(collection.id);
              } else {
                newIds.remove(collection.id);
              }
              onUpdate(newIds);
            },
          );
        }),
      ],
    );
  }

  String _getSourceLabel(String source) {
    switch (source) {
      case 'favorites':
        return 'Favorites';
      case 'all':
        return 'All Downloaded';
      case 'random':
        return 'Random by System';
      case 'collections':
      default:
        return 'Collections';
    }
  }
}
