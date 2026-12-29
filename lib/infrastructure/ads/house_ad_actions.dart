import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'package:pyro_purchase_core/pyro_purchase_core.dart';
import 'package:pyro_purchase_protocol/pyro_purchase_protocol.dart';
import 'package:pyro_purchase_ui/pyro_purchase_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../generated/app_localizations.dart';

/// Handles actions triggered by House Ads.
class HouseAdActionHandler {
  static Future<void> handleAction(
    BuildContext context,
    String actionId,
    String? actionData,
  ) async {
    debugPrint('[HouseAdAction] Triggered: $actionId, Data: $actionData');

    switch (actionId) {
      case 'open_store_vip':
        await _openVipStore(context);
        break;
      case 'url_launch':
        if (actionData != null) {
          await _launchUrl(actionData);
        }
        break;
      default:
        debugPrint('Unknown House Ad Action: $actionId');
    }
  }

  static Future<void> _openVipStore(BuildContext context) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final loc = AppLocalizations.of(context);
    final commercialState =
        container.read(commercialProvider).value ?? const CommercialState();

    final uiConfig = CommercialUIConfig(
      sheetTitle: loc.msg_promo_vip_title,
      sheetSubtitle: loc.msg_promo_vip_desc,
      buyButtonText: loc.msg_promo_vip_action,
      itemConfigs: const [
        CommercialItemUIConfig(
          productId: VipProductIdToken.monthly,
          title: 'VIP Monthly',
          isDefaultSelected: true,
        ),
        CommercialItemUIConfig(
          productId: VipProductIdToken.lifetime,
          title: 'VIP Lifetime',
          badge: 'BEST',
        ),
      ],
    );

    await CommercialPrivilegeSheet.show(
      context,
      uiConfig: uiConfig,
      entitlementState: commercialState,
      onBuyProduct: (productId) async {
        try {
          await container
              .read(purchaseEngineProvider.notifier)
              .purchaseNonConsumable(productId);
        } catch (e) {
          debugPrint('[HouseAdAction] Purchase failed: $e');
        }
      },
      onWatchAd: () async {
        await AdsRewarded.show(
          onUserEarnedReward: (_) {
            container.read(commercialProvider.notifier).grantTempAdFree(
                  DateTime.now().add(const Duration(days: 1)),
                );
          },
        );
      },
      onRestorePurchases: () async {
        try {
          await container
              .read(purchaseEngineProvider.notifier)
              .restorePurchases();
        } catch (e) {
          debugPrint('[HouseAdAction] Restore purchases failed: $e');
        }
      },
    );
  }

  static Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }
}
