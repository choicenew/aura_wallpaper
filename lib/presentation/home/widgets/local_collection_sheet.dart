import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/local/isar_service.dart';
import '../../../data/models/isar_collection_model.dart';
import '../../../data/models/isar_wallpaper_model.dart';
import 'package:isar_community/isar.dart';

class LocalCollectionSheet extends ConsumerStatefulWidget {
  const LocalCollectionSheet({super.key});

  @override
  ConsumerState<LocalCollectionSheet> createState() =>
      _LocalCollectionSheetState();
}

class _LocalCollectionSheetState extends ConsumerState<LocalCollectionSheet> {
  final TextEditingController _nameController = TextEditingController();
  final List<String> _selectedPaths = [];
  bool _isSaving = false;

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    try {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedPaths.addAll(images.map((image) => image.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking images: $e')),
        );
      }
    }
  }

  Future<void> _saveCollection() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a collection name')),
      );
      return;
    }

    // Constraint removed: Users can create empty collections
    // if (_selectedPaths.isEmpty) { ... }

    setState(() {
      _isSaving = true;
    });

    try {
      final isar = ref.read(isarInstanceProvider); // Alternatively use repo
      // Since we need to save Wallpapers first or together, direct Isar access or separate repo calls.
      // CollectionRepository handles Collection saving, but we need to create Wallpapers too.
      // IsarWallpaperRepository handles Wallpapers.

      final wallpaperUrls = <String>[];

      for (final path in _selectedPaths) {
        // Create Wallpaper Entity/Model
        // Ideally we should use the Repository.
        // But Repository expects WallpaperEntity.
        // Let's create proper entities if possible, or direct models if we are in "presentation/home" and have access.
        // `wallpaperRepository` returns `IsarWallpaperRepository` which implements `WallpaperRepository`.
        // Checks `WallpaperEntity`.

        // For simplicity, let's just use the path as the ID/URL for local files?
        // Or generate a UUID for the wallpaper and store path in localPath.
        // `WallpaperEntity` has `url`, `localPath`, etc.

        // Actually, for local collections, the "URL" in the collection `wallpaperUrls` list
        // should correspond to the `url` field of a stored wallpaper.
        // A local file path is not a stable URL if we want to sync, but for "Local Collection" it's fine.
        // Let's use `file://` scheme or just the path as the URL.

        final uuid = const Uuid().v4();
        // Construct a unique "URL" so it's queryable.
        // Using file path as URL is risky if user moves files, but valid for "local creation".
        final dummyUrl = 'local://${const Uuid().v4()}';

        final wallpaper = IsarWallpaperModel()
          ..uuid = uuid
          ..url = dummyUrl // Use a unique ID as URL to avoid collisions
          ..localPath = path
          ..sourceName = 'Local Import'
          ..timestamp = DateTime.now()
          ..type = 'local';

        // We can use isar directly since we are creating models.
        // Or map to Entity and use repo.
        // Let's use direct Isar transaction for atomicity.

        await isar.writeTxn(() async {
          await isar.isarWallpaperModels.put(wallpaper);
        });

        wallpaperUrls.add(dummyUrl);
      }

      final collection = IsarCollectionModel()
        ..id = Isar.autoIncrement
        ..uuid = const Uuid().v4()
        ..name = _nameController.text
        ..wallpaperUrls = wallpaperUrls
        ..isAutoChangeSource = false // Initialize with default value
        ..createdAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.isarCollectionModels.put(collection);
      });

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving collection: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('New Local Collection',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Collection Name',
              border: OutlineInputBorder(),
              filled: true,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('Add Images'),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _selectedPaths.isEmpty
                ? const Center(
                    child: Text('No images selected',
                        style: TextStyle(color: Colors.grey)))
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _selectedPaths.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(File(_selectedPaths[index]),
                              fit: BoxFit.cover),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: IconButton(
                              icon: const Icon(Icons.remove_circle,
                                  color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _selectedPaths.removeAt(index);
                                });
                              },
                            ),
                          )
                        ],
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveCollection,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Create Collection'),
            ),
          ),
        ],
      ),
    );
  }
}
