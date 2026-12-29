import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/wallpaper.dart';
import '../../../domain/entities/collection.dart';
import '../../../data/local/isar_service.dart';

class AddToCollectionSheet extends ConsumerWidget {
  final WallpaperEntity wallpaper;

  const AddToCollectionSheet({super.key, required this.wallpaper});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(collectionRepositoryProvider);

    return FutureBuilder<List<CollectionEntity>>(
      future: repository.getAllCollections(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
              height: 200, child: Center(child: CircularProgressIndicator()));
        }
        final liveCollections = snapshot.data ?? [];

        return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Add to Collection",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (liveCollections.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text("No collections found.",
                        style: TextStyle(color: Colors.white70)),
                  ),
                ],
                Flexible(
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: liveCollections.length,
                      itemBuilder: (context, index) {
                        final collection = liveCollections[index];
                        final isInCollection =
                            collection.wallpaperUrls.contains(wallpaper.url);
                        return ListTile(
                          leading: Icon(
                            isInCollection
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: isInCollection ? Colors.green : Colors.white,
                          ),
                          title: Text(collection.name,
                              style: const TextStyle(color: Colors.white)),
                          onTap: () async {
                            if (isInCollection) {
                              await repository.removeWallpaperFromCollection(
                                  collection.id, wallpaper.url);
                            } else {
                              await repository.addWallpaperToCollection(
                                  collection.id, wallpaper.url);
                            }
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(isInCollection
                                        ? 'Removed from ${collection.name}'
                                        : 'Added to ${collection.name}')),
                              );
                            }
                          },
                        );
                      }),
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.add, color: Colors.white),
                  title: const Text("Create New Collection",
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    _showCreateCollectionDialog(context, ref, wallpaper);
                  },
                ),
              ],
            ));
      },
    );
  }

  void _showCreateCollectionDialog(
      BuildContext context, WidgetRef ref, WallpaperEntity wallpaper) async {
    final TextEditingController controller = TextEditingController();
    // Read provider BEFORE async gap/dialog to avoid "ref used after unmount"
    final repository = ref.read(collectionRepositoryProvider);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("New Collection"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Collection Name"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                if (controller.text.isNotEmpty) {
                  final newCollection = CollectionEntity(
                    id: controller.text.toLowerCase().replaceAll(' ', '_') +
                        "_${DateTime.now().millisecondsSinceEpoch}",
                    name: controller.text,
                    createdAt: DateTime.now(),
                    wallpaperUrls: [wallpaper.url],
                    coverUrl: wallpaper.url,
                  );
                  await repository.saveCollection(newCollection);
                  if (context.mounted) {
                    Navigator.pop(context); // Close dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Created and added to ${newCollection.name}')),
                    );
                  }
                }
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }
}
