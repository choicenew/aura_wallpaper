import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/presentation/author/following_list_page.dart';
import 'package:aura_wallpaper/presentation/history/collections_list_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // [NEW]

class HistoryPage extends ConsumerWidget {
  final int initialIndex;

  const HistoryPage({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3, // [UPDATED]
      initialIndex: initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Memory'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "History"),
              Tab(text: "Collections"),
              Tab(text: "Following"), // [NEW]
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildHistoryList(ref),
            const CollectionsListWidget(),
            const FollowingListPage(), // [NEW]
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList(WidgetRef ref) {
    final repository = ref.watch(wallpaperRepositoryProvider);

    return FutureBuilder<List<WallpaperEntity>>(
      future: repository.getHistory(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final wallpapers = snapshot.data ?? [];
        if (wallpapers.isEmpty) {
          return const Center(child: Text('No history yet'));
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: wallpapers.length,
          itemBuilder: (context, index) {
            final wallpaper = wallpapers[index];
            return Image.network(
              wallpaper.url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
            );
          },
        );
      },
    );
  }
}
