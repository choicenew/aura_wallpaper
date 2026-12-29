import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magma_ads_package/magma.dart'; // [NEW] Magma
import '../../../../generated/app_localizations.dart';
import '../../../domain/engine/engine_provider.dart';

class WaterfallAdWidget extends ConsumerWidget {
  const WaterfallAdWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remoteConfig = ref.watch(wallpaperRemoteConfigServiceProvider);

    // Remote Toggle Check
    if (!remoteConfig.showNativeWaterfallAd) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Theme.of(context).cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // [NEW] Magma Native Ad (Adaptive Strategy)
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: MagmaNative(
                    style: NativeStyle.medium,
                  ),
                ),

                // Small "AD" label (Restored)
                Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Text(
                    AppLocalizations.of(context)!.adLabel,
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
