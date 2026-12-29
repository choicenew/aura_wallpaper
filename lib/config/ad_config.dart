import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';

AdsConfig get defaultAdsConfig => const AdsConfig(
      admobAppId: AdConstants.admobAppId,
      admobBannerId: AdConstants.bannerId,
      admobAdaptiveBannerId: AdConstants.adaptiveBannerId,
      admobInterstitialId: AdConstants.interstitialId,
      admobRewardedInterstitialId: AdConstants.rewardedInterstitialId,
      admobRewardedId: AdConstants.rewardedId,
      admobNativeId: AdConstants.nativeId,
      admobAppOpenId: AdConstants.appOpenId,
      // Unity Config
      unityGameIdAndroid: AdConstants.unityGameIdAndroid,
      unityGameIdIos: AdConstants.unityGameIdIos,
      unityBannerId: AdConstants.unityBannerPlacementId,
      unityInterstitialId: AdConstants.unityInterstitialPlacementId,
      unityRewardedId: AdConstants.unityRewardedPlacementId,
      // AppLovin Config (Assume similar constants exist or add placeholders)
      appLovinBannerId: 'TODO_APPLOVIN_ID',
      testMode: true, // Start with test mode
    );

class AdConstants {
  // AdMob Defaults (Test IDs or Production Fallbacks)
  static const String admobAppId =
      'ca-app-pub-3940256099942544~3347511713'; // Sample App ID
  static const String bannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String adaptiveBannerId =
      'ca-app-pub-3940256099942544/9214589741';
  static const String interstitialId = 'ca-app-pub-7500321599129263/8168005292';
  static const String rewardedInterstitialId =
      'ca-app-pub-7500321599129263/9525318991';
  static const String rewardedId = 'ca-app-pub-7500321599129263/9828571324';
  static const String nativeId = 'ca-app-pub-3940256099942544/2247696110';
  static const String appOpenId = 'ca-app-pub-7500321599129263/3146052402';

  // Unity Defaults
  static const String unityGameIdAndroid = '6028475';
  static const String unityGameIdIos = '6028474';

  static const String unityBannerPlacementId =
      'Banner_Android'; // Or Banner_iOS handled by logic
  static const String unityInterstitialPlacementId = 'Interstitial_Android';
  static const String unityRewardedPlacementId = 'Rewarded_Android';

  // Settings
  static const bool enableManualBanner = true;
}
