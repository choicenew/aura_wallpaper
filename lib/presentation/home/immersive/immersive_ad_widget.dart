import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magma_ads_package/magma.dart'; // [NEW] Magma
import '../../../../generated/app_localizations.dart';
import '../../../domain/engine/engine_provider.dart';

class FeedAdWidget extends ConsumerWidget {
  const FeedAdWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remoteConfig = ref.watch(wallpaperRemoteConfigServiceProvider);

    // Remote Toggle Check
    if (!remoteConfig.showNativeFeedAd) {
      return const SizedBox.shrink();
    }

    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // [NEW] Magma Native Ad (Fullscreen Strategy)
          Center(
            child: MagmaNative(
              style: NativeStyle.medium,
            ),
          ),

          // Sponsored Label (Overlay)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                AppLocalizations.of(context)!.sponsored,
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
