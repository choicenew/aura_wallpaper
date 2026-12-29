import 'package:flutter/material.dart';
import '../../widgets/sidebar_action_button.dart';

class FeedActionSidebar extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final VoidCallback? onShare;
  final VoidCallback? onCollect;
  final VoidCallback? onSetWallpaper; // [NEW]

  const FeedActionSidebar({
    super.key,
    required this.isFavorite,
    this.onLike,
    this.onSave,
    this.onShare,
    this.onCollect,
    this.onSetWallpaper, // [NEW]
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SidebarActionButton(
          icon: isFavorite ? Icons.favorite : Icons.favorite_border,
          label: "Like",
          onTap: onLike ?? () {},
          color: isFavorite ? Colors.red : Colors.white,
        ),
        const SizedBox(height: 20),
        // [NEW] Set Wallpaper Button
        SidebarActionButton(
          icon: Icons.wallpaper,
          label: "Set",
          onTap: onSetWallpaper ?? () {},
        ),
        const SizedBox(height: 20),
        SidebarActionButton(
          icon: Icons.download,
          label: "Save",
          onTap: onSave ?? () {},
        ),
        const SizedBox(height: 20),
        SidebarActionButton(
          icon: Icons.bookmark_add_outlined,
          label: "Collect",
          onTap: onCollect ?? () {},
        ),
        const SizedBox(height: 20),
        SidebarActionButton(
          icon: Icons.share,
          label: "Share",
          onTap: onShare ?? () {},
        ),
      ],
    );
  }
}
