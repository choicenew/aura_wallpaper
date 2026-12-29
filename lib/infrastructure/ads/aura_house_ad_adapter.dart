import 'package:flutter/material.dart';
import 'package:magma_ads_package/magma.dart'; // MagmaHouseAdapter is exported here
import 'package:magma_ads_package/src/networks/magma_house_adapter.dart'; // Explicit import if needed, but magma.dart should have it.
// Actually magma.dart exports 'src/networks/magma_house_adapter.dart';

import '../../domain/models/house_ad_config.dart';
import 'house_ad_actions.dart';
import '../../../generated/app_localizations.dart';

enum UserAdState { newUser, active, churnRisk }

class AuraHouseAdAdapter extends MagmaHouseAdapter {
  // Simulating User State (In real app, this would come from a Provider)
  final UserAdState _currentUserState = UserAdState.active;

  // --- Configuration ---

  // 1. IAP Ads (Internal Purchase)
  final List<HouseAdConfig> _iapAds = [
    const HouseAdConfig(
      id: 'vip_promo_1',
      type: HouseAdType.iap,
      weight: 100,
      title: 'msg_promo_vip_title',
      desc: 'msg_promo_vip_desc',
      useLocalization: true,
      actionId: 'open_store_vip',
      iconAssets: 'assets/images/vip_icon.png',
    ),
  ];

  // 2. Cross Promo Ads (Other Apps)
  final List<HouseAdConfig> _crossPromoAds = [
    const HouseAdConfig(
      id: 'promo_app_A',
      type: HouseAdType.crossPromo,
      weight: 50,
      title: 'Super Cleaner', // Raw String
      desc: 'Boost your phone speed!', // Raw String
      useLocalization: false,
      actionId: 'url_launch',
      actionData:
          'https://play.google.com/store/apps/details?id=com.example.cleaner',
      iconAssets: 'assets/images/app_a_icon.png', // Placeholder
    ),
    const HouseAdConfig(
      id: 'promo_app_B',
      type: HouseAdType.crossPromo,
      weight: 30,
      title: 'Funny Jokes',
      desc: 'Daily laughter guaranteed',
      useLocalization: false,
      actionId: 'url_launch',
      actionData:
          'https://play.google.com/store/apps/details?id=com.example.jokes',
      iconAssets: 'assets/images/app_b_icon.png',
    ),
    const HouseAdConfig(
      id: 'promo_app_C',
      type: HouseAdType.crossPromo,
      weight: 20,
      title: 'PDF Reader',
      desc: 'Read all configs easily',
      useLocalization: false,
      actionId: 'url_launch',
      actionData:
          'https://play.google.com/store/apps/details?id=com.example.pdf',
      iconAssets: 'assets/images/app_c_icon.png',
    ),
  ];

  @override
  Widget buildBanner(String placementId) {
    final ad = _selectAd();
    if (ad == null) return const SizedBox.shrink();

    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        onTap: () => HouseAdActionHandler.handleAction(
            context, ad.actionId, ad.actionData),
        child: Container(
          color:
              ad.type == HouseAdType.iap ? Colors.amber[100] : Colors.blue[50],
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Icon (Responsive)
              SizedBox(
                width: 24,
                height: 24,
                child: _buildIcon(ad),
              ),
              const SizedBox(width: 12),
              // Text
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getText(context, ad.title, ad.useLocalization),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87),
                      maxLines: 1,
                    ),
                    Text(
                      _getText(context, ad.desc, ad.useLocalization),
                      style:
                          const TextStyle(fontSize: 10, color: Colors.black54),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              // CTA
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ad.type == HouseAdType.iap
                      ? _getText(context, 'msg_promo_vip_action', true)
                      : "Install",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget buildNative(String placementId, NativeStyle style) {
    final ad = _selectAd();
    if (ad == null) return const SizedBox.shrink();

    return LayoutBuilder(builder: (context, constraints) {
      final maxHeight = constraints.maxHeight;
      final maxWidth = constraints.maxWidth;
      // Heuristic: If height < 120, treat as "Small/Adaptive" (Banner-like Native)
      // If height >= 120, treat as "Medium/Large" (Card)
      final isSmall = maxHeight < 120 && maxHeight > 0;
      // If height is very large or infinite, and we are medium/large, we can expand.

      return GestureDetector(
        onTap: () => HouseAdActionHandler.handleAction(
            context, ad.actionId, ad.actionData),
        child: Container(
          width: maxWidth,
          height: maxHeight == double.infinity
              ? null
              : maxHeight, // Respect unbounded height if needed
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: ad.type == HouseAdType.iap
                ? LinearGradient(
                    colors: [Colors.purple.shade50, Colors.purple.shade100])
                : LinearGradient(
                    colors: [Colors.blue.shade50, Colors.blue.shade100]),
            border: Border.all(
              color: ad.type == HouseAdType.iap
                  ? Colors.purple.withOpacity(0.3)
                  : Colors.blue.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: isSmall
              ? _buildSmallNative(context, ad)
              : _buildMediumLargeNative(context, ad, maxHeight),
        ),
      );
    });
  }

  // Layout 1: Small / Adaptive (Horizontal Row)
  Widget _buildSmallNative(BuildContext context, HouseAdConfig ad) {
    return Row(
      children: [
        // Icon (Responsive)
        SizedBox(
          width: 40,
          height: 40,
          child: _buildIcon(ad),
        ),
        const SizedBox(width: 12),

        // Text Info
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getText(context, ad.title, ad.useLocalization),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: ad.type == HouseAdType.iap
                        ? Colors.purple
                        : Colors.blue[900]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                _getText(context, ad.desc, ad.useLocalization),
                style: TextStyle(
                    fontSize: 11,
                    color: ad.type == HouseAdType.iap
                        ? Colors.purpleAccent
                        : Colors.blueGrey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // CTA Button (Compact)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ad.type == HouseAdType.iap ? Colors.purple : Colors.blue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            ad.type == HouseAdType.iap
                ? _getText(context, 'msg_promo_vip_action', true)
                : "Install",
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  // Layout 2: Medium / Large / Fullscreen (Vertical Column)
  Widget _buildMediumLargeNative(
      BuildContext context, HouseAdConfig ad, double maxHeight) {
    final isFullscreen = maxHeight > 400; // Heuristic for large format

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Big Icon (scale with available space if huge)
        Expanded(
          flex: 2,
          child: _buildIcon(ad, fit: BoxFit.contain),
        ),
        const SizedBox(height: 12),

        // Title
        Text(
          _getText(context, ad.title, ad.useLocalization),
          style: TextStyle(
              fontSize: isFullscreen ? 24 : 18,
              fontWeight: FontWeight.bold,
              color: ad.type == HouseAdType.iap
                  ? Colors.purple
                  : Colors.blue[900]),
          textAlign: TextAlign.center,
          maxLines: 1,
        ),
        const SizedBox(height: 8),

        // Desc
        Text(
          _getText(context, ad.desc, ad.useLocalization),
          style: TextStyle(
              fontSize: isFullscreen ? 16 : 12,
              color: ad.type == HouseAdType.iap
                  ? Colors.purpleAccent
                  : Colors.blueGrey),
          textAlign: TextAlign.center,
          maxLines: 3,
        ),

        SizedBox(height: isFullscreen ? 32 : 16),

        // CTA Button (Full Width)
        Container(
          width: double.infinity,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: ad.type == HouseAdType.iap ? Colors.purple : Colors.blue,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color:
                      (ad.type == HouseAdType.iap ? Colors.purple : Colors.blue)
                          .withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]),
          child: Text(
            ad.type == HouseAdType.iap
                ? _getText(context, 'msg_promo_vip_action', true)
                : "Install Now",
            style: TextStyle(
                color: Colors.white,
                fontSize: isFullscreen ? 16 : 14,
                fontWeight: FontWeight.bold),
          ),
        ),
        if (isFullscreen) const Spacer(flex: 1),
      ],
    );
  }

  // --- Weighted Logic ---

  HouseAdConfig? _selectAd() {
    // 1. Determine Strategy based on User State (Category Selection)
    final isIapStrategy = _shouldShowIap(_currentUserState);

    // 2. Select Pool
    final pool = isIapStrategy ? _iapAds : _crossPromoAds;
    if (pool.isEmpty) {
      // Fallback to other pool if preferred is empty
      final fallbackPool = isIapStrategy ? _crossPromoAds : _iapAds;
      if (fallbackPool.isEmpty) return null;
      return _weightedSelect(fallbackPool);
    }

    // 3. Select Item from Pool
    return _weightedSelect(pool);
  }

  bool _shouldShowIap(UserAdState state) {
    final random = DateTime.now().millisecondsSinceEpoch % 100; // 0-99

    // Configurable thresholds
    int iapThreshold = 50; // default

    switch (state) {
      case UserAdState.newUser:
        iapThreshold = 90; // 90% IAP
        break;
      case UserAdState.active:
        iapThreshold = 50; // 50% IAP
        break;
      case UserAdState.churnRisk:
        iapThreshold = 20; // 20% IAP (80% Cross Promo)
        break;
    }

    return random < iapThreshold;
  }

  HouseAdConfig? _weightedSelect(List<HouseAdConfig> items) {
    if (items.isEmpty) return null;

    int totalWeight = items.fold(0, (sum, item) => sum + item.weight);
    if (totalWeight <= 0) return items.first;

    int randomPoint = DateTime.now().millisecondsSinceEpoch % totalWeight;
    int currentSum = 0;

    for (var item in items) {
      currentSum += item.weight;
      if (randomPoint < currentSum) {
        return item;
      }
    }
    return items.last;
  }

  // --- Icon Helper ---

  Widget _buildIcon(HouseAdConfig ad, {BoxFit fit = BoxFit.cover}) {
    if (ad.iconAssets != null && ad.iconAssets!.isNotEmpty) {
      // If it's a real asset path
      return Image.asset(
        ad.iconAssets!,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(ad),
      );
    }
    return _buildFallbackIcon(ad);
  }

  Widget _buildFallbackIcon(HouseAdConfig ad) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Icon(
        ad.type == HouseAdType.iap ? Icons.diamond : Icons.rocket_launch,
        color: ad.type == HouseAdType.iap ? Colors.purple : Colors.blueAccent,
      ),
    );
  }

  // --- Helper ---

  String _getText(BuildContext context, String text, bool localize) {
    if (!localize) return text;

    final loc = AppLocalizations.of(context);
    switch (text) {
      case 'msg_promo_vip_title':
        return loc.msg_promo_vip_title;
      case 'msg_promo_vip_desc':
        return loc.msg_promo_vip_desc;
      case 'msg_promo_vip_action':
        return loc.msg_promo_vip_action;
      default:
        return text;
    }
  }

  // Stubs for other methods
  @override
  Future<void> loadInterstitial(String placementId) async {}
  @override
  Future<void> showInterstitial() async {}
  @override
  Future<void> loadRewarded(String placementId) async {}
  @override
  Future<void> showRewarded(Function(MagmaRewardItem p1) onReward) async {}
}
