import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/isar_service.dart';
import '../../domain/entities/collection.dart';
import 'collection_detail_page.dart';
import '../home/widgets/local_collection_sheet.dart';

class CollectionsListWidget extends ConsumerWidget {
  const CollectionsListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(collectionRepositoryProvider);

    return FutureBuilder<List<CollectionEntity>>(
      future: repository.getAllCollections(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final collections = snapshot.data ?? [];
        if (collections.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.folder_open, size: 60, color: Colors.white54),
                const SizedBox(height: 16),
                const Text('No Collections',
                    style: TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _createCollectionDialog(context, ref),
                  child: const Text('Create New'),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.8,
          ),
          itemCount: collections.length + 1, // +1 for Add New
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildAddCard(context, ref);
            }
            final collection = collections[index - 1];
            return _buildCollectionCard(context, collection);
          },
        );
      },
    );
  }

  Widget _buildAddCard(BuildContext context, WidgetRef ref) {
    return Card(
      color: Colors.white10,
      child: InkWell(
        onTap: () => _createCollectionDialog(context, ref),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 40, color: Colors.white),
              Text("Create", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionCard(
      BuildContext context, CollectionEntity collection) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    CollectionDetailPage(collection: collection)),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (collection.coverUrl != null)
              Image.network(collection.coverUrl!, fit: BoxFit.cover)
            else
              Container(color: Colors.grey[800]),
            Container(
              alignment: Alignment.bottomCenter,
              color: Colors.black45,
              padding: const EdgeInsets.all(8),
              child: Text(
                collection.name,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createCollectionDialog(
      BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocalCollectionSheet(),
    );

    if (result == true) {
      // Logic to refresh list if needed, currently FutureBuilder might need trigger.
      // But since we navigate back or use simple state, let's just force rebuild or
      // assume user navigates away and back.
      // Ideally convert to ConsumerStatefulWidget and call setState.
      (context as Element).markNeedsBuild();
    }
  }
}
