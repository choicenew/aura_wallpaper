import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import '../../data/local/isar_service.dart';
import '../../data/models/isar_collection_model.dart';
import '../../domain/entities/collection.dart';

class CollectionDetailPage extends ConsumerStatefulWidget {
  final CollectionEntity collection;

  const CollectionDetailPage({super.key, required this.collection});

  @override
  ConsumerState<CollectionDetailPage> createState() =>
      _CollectionDetailPageState();
}

class _CollectionDetailPageState extends ConsumerState<CollectionDetailPage> {
  bool _isAutoSource = false;

  @override
  void initState() {
    super.initState();
    _loadAutoSourceSetting();
  }

  Future<void> _loadAutoSourceSetting() async {
    final isar = ref.read(isarInstanceProvider);
    final model = await isar.isarCollectionModels
        .filter()
        .uuidEqualTo(widget.collection.id)
        .findFirst();
    if (mounted) {
      setState(() {
        _isAutoSource = model?.isAutoChangeSource ?? false;
      });
    }
  }

  Future<void> _toggleAutoSource(bool value) async {
    setState(() {
      _isAutoSource = value;
    });

    final isar = ref.read(isarInstanceProvider);
    await isar.writeTxn(() async {
      final model = await isar.isarCollectionModels
          .filter()
          .uuidEqualTo(widget.collection.id)
          .findFirst();
      if (model != null) {
        model.isAutoChangeSource = value;
        await isar.isarCollectionModels.put(model);
      }
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? '已启用「${widget.collection.name}」作为自动壁纸源' : '已禁用自动壁纸源',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.collection.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Edit collection name
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              // TODO: Delete collection
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Auto Source Toggle
          Material(
            color: Colors.amber.withValues(alpha: 0.1),
            child: SwitchListTile(
              title: const Text(
                "作为自动壁纸源",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("启用后，壁纸将从此收藏集自动轮换"),
              value: _isAutoSource,
              activeThumbColor: Colors.amber,
              onChanged: _toggleAutoSource,
            ),
          ),
          const Divider(height: 1),

          // Wallpaper Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: widget.collection.wallpaperUrls.length,
              itemBuilder: (context, index) {
                final url = widget.collection.wallpaperUrls[index];
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(url),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    // Remove button
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () async {
                            final repository =
                                ref.read(collectionRepositoryProvider);
                            await repository.removeWallpaperFromCollection(
                                widget.collection.id, url);
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
