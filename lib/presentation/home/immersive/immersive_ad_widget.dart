import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';
import '../../../../generated/app_localizations.dart';
import '../../../domain/engine/engine_provider.dart';
import '../../../infrastructure/services/magma_bridge_service.dart';

class FeedAdWidget extends ConsumerWidget {
  const FeedAdWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remoteConfig = ref.watch(wallpaperRemoteConfigServiceProvider);
    final tier = ref.watch(activeAdTierProvider);

    // Remote Toggle & Strategy Tier Check
    if (!remoteConfig.showNativeFeedAd || tier == AdTrafficTier.none) {
      return const SizedBox.shrink();
    }

    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Pyro Ads Hub Native Ad
          Center(
            child: AdsNative(
              tier: tier,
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
                AppLocalizations.of(context).sponsored,
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
