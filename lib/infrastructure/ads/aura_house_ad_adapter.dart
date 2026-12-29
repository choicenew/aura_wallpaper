import 'package:flutter/material.dart';
import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';
import 'package:pyro_house_ads/pyro_house_ads.dart';

import '../../../generated/app_localizations.dart';
import 'house_ad_actions.dart';

/// Aura Wallpaper house ads & cross-promotion adapter backed by [PyroHouseAdsAdapter].
class AuraHouseAdAdapter extends PyroHouseAdsAdapter {
  AuraHouseAdAdapter({HouseAdsManager? manager})
      : super(manager ?? _createConfiguredManager());

  static const String _currentPackageName = 'com.aura.wallpaper';

  static final List<MatrixAppItem> _matrixApps = [
    const MatrixAppItem(
      packageName: _currentPackageName,
      titleKey: 'msg_promo_vip_title',
      descKey: 'msg_promo_vip_desc',
      ctaKey: 'msg_promo_vip_action',
      icon: Icons.diamond_rounded,
      gradientColors: [Color(0xFF7B1FA2), Color(0xFFAB47BC)],
      vipRoute: '/vip_store',
      weight: 100,
      badgeText: 'VIP',
    ),
    const MatrixAppItem(
      packageName: 'com.example.cleaner',
      titleKey: 'promo_app_a_title',
      descKey: 'promo_app_a_desc',
      defaultTitle: 'Super Cleaner',
      defaultDesc: 'Boost your phone speed!',
      icon: Icons.cleaning_services_rounded,
      gradientColors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
      weight: 50,
    ),
    const MatrixAppItem(
      packageName: 'com.example.jokes',
      titleKey: 'promo_app_b_title',
      descKey: 'promo_app_b_desc',
      defaultTitle: 'Funny Jokes',
      defaultDesc: 'Daily laughter guaranteed',
      icon: Icons.sentiment_very_satisfied_rounded,
      gradientColors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
      weight: 30,
    ),
    const MatrixAppItem(
      packageName: 'com.example.pdf',
      titleKey: 'promo_app_c_title',
      descKey: 'promo_app_c_desc',
      defaultTitle: 'PDF Reader',
      defaultDesc: 'Read all configs easily',
      icon: Icons.picture_as_pdf_rounded,
      gradientColors: [Color(0xFFC62828), Color(0xFFEF5350)],
      weight: 20,
    ),
  ];

  static HouseAdsManager _createConfiguredManager() {
    final houseManager = defaultHouseAdsManager;
    houseManager.init(
      currentPackageName: _currentPackageName,
      matrixApps: _matrixApps,
      stringResolver: _resolveLocalizedText,
      onNavigateVip: (context, vipRoute) {
        HouseAdActionHandler.handleAction(context, 'open_store_vip', vipRoute);
      },
      onLaunchStore: (context, packageName) {
        HouseAdActionHandler.handleAction(
          context,
          'url_launch',
          'https://play.google.com/store/apps/details?id=$packageName',
        );
      },
    );
    return houseManager;
  }

  static String _resolveLocalizedText(BuildContext context, String key) {
    final loc = AppLocalizations.of(context);
    switch (key) {
      case 'msg_promo_vip_title':
        return loc.msg_promo_vip_title;
      case 'msg_promo_vip_desc':
        return loc.msg_promo_vip_desc;
      case 'msg_promo_vip_action':
        return loc.msg_promo_vip_action;
      default:
        return key;
    }
  }

  /// Updates the user ad lifecycle state used by [HouseAdScheduler].
  void updateUserAdState(UserAdState newState) {
    manager.updateUserAdState(newState);
  }

  @override
  Widget buildBanner(String placementId) {
    return HouseAdWidget(
      slot: HouseAdSlotType.anchoredBanner,
      manager: manager,
    );
  }

  @override
  Widget buildNative(String placementId, NativeStyle style) {
    final slot = style == NativeStyle.small
        ? HouseAdSlotType.nativeSmall
        : style == NativeStyle.large
            ? HouseAdSlotType.nativeLarge
            : HouseAdSlotType.nativeMedium;
    return HouseAdWidget(
      slot: slot,
      manager: manager,
    );
  }
}
