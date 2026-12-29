import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';
import '../../../../generated/app_localizations.dart';
import '../../../domain/engine/engine_provider.dart';
import '../../../infrastructure/services/magma_bridge_service.dart';

class WaterfallAdWidget extends ConsumerWidget {
  const WaterfallAdWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remoteConfig = ref.watch(wallpaperRemoteConfigServiceProvider);
    final tier = ref.watch(activeAdTierProvider);

    // Remote Toggle & Strategy Tier Check
    if (!remoteConfig.showNativeWaterfallAd || tier == AdTrafficTier.none) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Theme.of(context).cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // Pyro Ads Hub Native Ad
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: AdsNative(
                    tier: tier,
                    style: NativeStyle.medium,
                  ),
                ),

                // Small "AD" label
                Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Text(
                    AppLocalizations.of(context).adLabel,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
