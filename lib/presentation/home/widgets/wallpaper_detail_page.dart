import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/infrastructure/search/search_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:aura_wallpaper/presentation/home/common/wallpaper_card.dart';
import 'package:aura_wallpaper/presentation/widgets/translated_text.dart';

// Provider to fetch details
final wallpaperDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, wallpaperId) async {
  // We need to access the wallpaper entity to get the sourceId, but family only takes one arg.
  // We can't access "widget" here.
  // Workaround: Pass a composite key or just look it up if possible?
  // Easier: Pass the sourceId AND wallpaperId as a tuple/string, or just assume we can find it.
  // But wait, the provider only accepts one argument in .family usually unless using a tuple.
  // Let's modify the consumer to pass necessary info or just use the service directly in initState/build is messy.
  // Better: Create a provider that accepts an object.
  throw UnimplementedError("Use wallpaperDetailArgsProvider instead");
});

class DetailArgs {
  final String sourceId;
  final String wallpaperId;
  DetailArgs(this.sourceId, this.wallpaperId);

  @override
  bool operator ==(Object other) =>
      other is DetailArgs &&
      other.sourceId == sourceId &&
      other.wallpaperId == wallpaperId;

  @override
  int get hashCode => Object.hash(sourceId, wallpaperId);
}

final wallpaperDetailArgsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, DetailArgs>((ref, args) async {
  final searchService = ref.watch(searchServiceProvider);
  return searchService.getDetail(args.sourceId, args.wallpaperId);
});

class WallpaperDetailPage extends ConsumerStatefulWidget {
  final WallpaperEntity wallpaper;

  const WallpaperDetailPage({super.key, required this.wallpaper});

  @override
  ConsumerState<WallpaperDetailPage> createState() =>
      _WallpaperDetailPageState();
}

class _WallpaperDetailPageState extends ConsumerState<WallpaperDetailPage> {
  @override
  Widget build(BuildContext context) {
    if (widget.wallpaper.id == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: WallpaperCard(
          wallpaper: widget.wallpaper,
          showBackButton: true,
          adPlacement: 'detail_page',
        ),
      );
    }

    final sourceId = widget.wallpaper.sourceId;
    final detailAsync = ref.watch(wallpaperDetailArgsProvider(
        DetailArgs(sourceId, widget.wallpaper.id!)));

    return Scaffold(
      backgroundColor: Colors.black,
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) {
          print('[WallpaperDetailPage] Provider Error: $err');
          print(stack);
          return WallpaperCard(
            wallpaper: widget.wallpaper,
            showBackButton: true,
            adPlacement: 'detail_page',
          );
        },
        data: (detail) {
          if (detail == null) {
            print('[WallpaperDetailPage] Detail is null, fallback.');
            return WallpaperCard(
              wallpaper: widget.wallpaper,
              showBackButton: true,
              adPlacement: 'detail_page',
            );
          }
          print(
              '[WallpaperDetailPage] Detail Received: keys=${detail.keys.toList()}');
          print('[WallpaperDetailPage] Tags: ${detail['tags']}');
          print(
              '[WallpaperDetailPage] Tools: ${detail['software_items'] ?? detail['tools']}');
          print('[WallpaperDetailPage] Views: ${detail['views_count']}');

          // Data Extraction with Safe Defaults
          final images = (detail['images'] as List?)?.cast<String>() ??
              [widget.wallpaper.url];
          final title = detail['title'] ?? widget.wallpaper.sourceName;
          final description = (detail['description'] as String?)
              ?.replaceAll(RegExp(r'<[^>]*>'), '')
              .trim();
          final tags =
              (detail['tags'] as List?)?.map((e) => e.toString()).toList();
          final tools = (detail['software_items'] as List?) ??
              (detail['tools'] as List?); // Support both keys
          final authorName = detail['author'];
          final authorAvatar = detail['authorAvatar'];
          final publishDate = detail['published_at'];

          // Stats
          final views = detail['views_count'];
          final likes = detail['likes_count'];

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. Header with Parallax & Gradient
              SliverAppBar(
                backgroundColor: Colors.transparent,
                expandedHeight: 500.0,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: images.first,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            Container(color: Colors.grey[900]),
                      ),
                      // Gradient for legibility
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.4),
                              Colors.transparent,
                              Colors.black.withOpacity(0.9),
                            ],
                            stops: const [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),

              // 2. Info Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Author Row (Optional)
                      if (authorName != null &&
                          (authorName as String).isNotEmpty)
                        Row(
                          children: [
                            if (authorAvatar != null)
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundImage:
                                      CachedNetworkImageProvider(authorAvatar),
                                  backgroundColor: Colors.grey[800],
                                ),
                              ),
                            if (authorAvatar != null) const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authorName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (publishDate != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2.0),
                                      child: Text(
                                        _formatDate(publishDate),
                                        style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 24),

                      // Stats Row (Optional)
                      if (views != null || likes != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              if (views != null)
                                _buildStatItem(Icons.remove_red_eye,
                                    _formatCount(views), "Views"),
                              if (views != null && likes != null)
                                _buildVerticalDivider(),
                              if (likes != null)
                                _buildStatItem(Icons.thumb_up,
                                    _formatCount(likes), "Likes"),
                            ],
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Description (Optional)
                      if (description != null &&
                          (description as String).isNotEmpty) ...[
                        _buildSectionTitle("ABOUT"),
                        Text(
                          description,
                          style: const TextStyle(
                              color: Colors.white70, height: 1.6, fontSize: 15),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // Tools / Software (Optional)
                      if (tools != null && (tools as List).isNotEmpty) ...[
                        _buildSectionTitle("TOOLS USED"),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: tools.map<Widget>((tool) {
                            // Support simpler list of strings or list of maps
                            String name = '';
                            String? icon;
                            if (tool is String) {
                              name = tool;
                            } else if (tool is Map) {
                              name = tool['name'] ?? '';
                              icon = tool['icon_url'];
                            }

                            if (name.isEmpty) return const SizedBox.shrink();

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (icon != null) ...[
                                    CachedNetworkImage(
                                        imageUrl: icon, width: 20, height: 20),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(name,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13)),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // Tags (Optional)
                      if (tags != null && tags.isNotEmpty) ...[
                        _buildSectionTitle("TAGS"),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tags.map<Widget>((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white24),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: TranslatedText(
                                tag,
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 13),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 40),
                      ],

                      const Divider(color: Colors.white10),
                      const SizedBox(height: 20),
                      if (images.length > 1)
                        _buildSectionTitle("GALLERY (${images.length})"),
                    ],
                  ),
                ),
              ),

              // 3. Remaining Images Loop
              if (images.length > 1)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == 0)
                        return const SizedBox.shrink(); // Skip First
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2.0),
                        child: CachedNetworkImage(
                          imageUrl: images[index],
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(height: 200, color: Colors.grey[900]),
                          errorWidget: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      );
                    },
                    childCount: images.length,
                  ),
                ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 50)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
            color: Colors.white30,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 30, width: 1, color: Colors.white10);
  }

  String _formatCount(dynamic count) {
    if (count == null) return '0';
    int num = count is int ? count : int.tryParse(count.toString()) ?? 0;
    if (num >= 1000) {
      return '${(num / 1000).toStringAsFixed(1)}k';
    }
    return num.toString();
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      DateTime date = DateTime.parse(dateStr.toString());
      return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }
}
