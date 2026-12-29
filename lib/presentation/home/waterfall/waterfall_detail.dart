import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/wallpaper_card.dart';

class ImageDetailScreen extends ConsumerStatefulWidget {
  final WallpaperEntity wallpaper;

  const ImageDetailScreen({super.key, required this.wallpaper});

  @override
  ConsumerState<ImageDetailScreen> createState() => _ImageDetailScreenState();
}

class _ImageDetailScreenState extends ConsumerState<ImageDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: WallpaperCard(
        wallpaper: widget.wallpaper,
        onDoubleTap: () {
          // Optional additional logic
        },
        showBackButton: true,
        showSearchButton: true,
        adPlacement: 'waterfall_detail',
      ),
    );
  }
}
