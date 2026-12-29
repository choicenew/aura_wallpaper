import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import '../feed_notifier.dart';
import '../feed_item_model.dart';
import 'immersive_ad_widget.dart';
import '../common/wallpaper_card.dart';
// unused import removed

import '../common/loading_skeleton.dart';

class ImmersiveFeedWidget extends ConsumerWidget {
  const ImmersiveFeedWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(feedProvider);
    final notifier = ref.read(feedProvider.notifier);

    // Removed unused accentColor variable

    if (state.isLoading && state.items.isEmpty) {
      return const ImmersiveLoadingSkeleton();
    }

    if (!state.isLoading && state.items.isEmpty) {
      return Container(
          color: Colors.black,
          child: const Center(
              child: Text("No items", style: TextStyle(color: Colors.white))));
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: state.items.length,
      onPageChanged: (index) => notifier.onPageChanged(index),
      itemBuilder: (context, index) {
        final item = state.items[index];
        if (item.type == FeedItemType.ad) {
          return const Center(child: FeedAdWidget());
        } else {
          return _buildWallpaperItem(context, ref, index, item.wallpaper!);
        }
      },
    );
  }

  Widget _buildWallpaperItem(BuildContext context, WidgetRef ref, int index,
      WallpaperEntity wallpaper) {
    return WallpaperCard(
      wallpaper: wallpaper,
      // onLike, onSave, onCollect, onDislike removed - handled internally
      onDoubleTap: () {
        // Optional: Perform any additional parent logic if needed
        // The card handles the Like action itself
      },
      adPlacement: 'immersive_feed',
    );
  }
}
