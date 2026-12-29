import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'feed_notifier.dart';
import '../search/search_page.dart';
import '../settings/settings_screen.dart';
import '../settings/config_provider.dart';
import 'waterfall/waterfall_feed.dart';
import 'common/app_banner_ad.dart';
import 'immersive/immersive_feed.dart';
import 'common/dislike_button.dart';

class UnifiedFeedPage extends ConsumerStatefulWidget {
  const UnifiedFeedPage({super.key});

  @override
  ConsumerState<UnifiedFeedPage> createState() => _UnifiedFeedPageState();
}

class _UnifiedFeedPageState extends ConsumerState<UnifiedFeedPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedProvider.notifier).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final isWaterfall = config.layoutMode == 'waterfall';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Content Layer
                if (isWaterfall)
                  const Padding(
                    padding: EdgeInsets.only(top: 80), // Space for top buttons
                    child: WaterfallFeedWidget(),
                  )
                else
                  const ImmersiveFeedWidget(),

                // Settings Button (Fixed position)
                Positioned(
                  top: 50,
                  left: 20,
                  child: IconButton(
                    icon: Icon(Icons.settings,
                        color: isWaterfall
                            ? Theme.of(context).iconTheme.color
                            : Colors.white,
                        size: 30,
                        shadows: const [
                          Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4.0,
                              color: Colors.black54)
                        ]),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (context) => const SettingsScreen()),
                      );
                    },
                  ),
                ),

                // Search Button (Fixed position)
                Positioned(
                  top: 50,
                  right: 20,
                  child: IconButton(
                    icon: Icon(Icons.search,
                        color: isWaterfall
                            ? Theme.of(context).iconTheme.color
                            : Colors.white,
                        size: 30,
                        shadows: const [
                          Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4.0,
                              color: Colors.black54)
                        ]),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (context) => const SearchPage()),
                      );
                    },
                  ),
                ),

                // Banner Ad (Immersive Only)
                if (!isWaterfall)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: AppBannerAd(
                      placement: 'home_feed',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
