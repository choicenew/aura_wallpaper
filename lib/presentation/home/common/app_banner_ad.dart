import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';
import '../../../domain/engine/engine_provider.dart';
import '../../../infrastructure/services/magma_bridge_service.dart';
import '../../settings/config_provider.dart';

class AppBannerAd extends ConsumerStatefulWidget {
  final double maxHeight;
  final String placement;
  // adInfo removed as Magma handles units internally via Strategy

  const AppBannerAd({
    super.key,
    required this.placement,
    this.maxHeight = 60.0, // Standard Banner Height
    // Legacy param support (ignored or deprecated)
    dynamic adInfo,
  });

  @override
  ConsumerState<AppBannerAd> createState() => _AppBannerAdState();
}

class _AppBannerAdState extends ConsumerState<AppBannerAd> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _checkVisibility();
  }

  @override
  void didUpdateWidget(covariant AppBannerAd oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placement != widget.placement) {
      _checkVisibility();
    }
  }

  Future<void> _checkVisibility() async {
    // Visibility logic remains the same
    final remoteConfig = ref.read(wallpaperRemoteConfigServiceProvider);

    // 1. Manual Override
    if (remoteConfig.enableManualBanner) {
      if (mounted) setState(() => _isVisible = true);
      return;
    }

    // 2. Placement Logic
    try {
      String configKey = 'show_banner_${widget.placement}';
      // Simplified: Assume config keys exist for placements
      // Or keep original logic if strict mapping is needed.
      // Keeping original complex mapping for safety:

      if (widget.placement == 'home_feed') {
        final config = ref.read(configProvider);
        if (config.layoutMode == 'waterfall') {
          configKey = 'show_banner_home_feed_waterfall';
        } else {
          configKey = 'show_banner_home_feed_immersive';
        }
      } else if (widget.placement == 'image_detail') {
        configKey = 'show_image_detail_banner';
      }

      final isEnabled = remoteConfig.shouldShowBanner(configKey);
      if (mounted) setState(() => _isVisible = isEnabled);
    } catch (e) {
      debugPrint('Ad Config Check Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tier = ref.watch(activeAdTierProvider);
    if (!_isVisible || tier == AdTrafficTier.none) {
      return const SizedBox.shrink();
    }

    return Container(
      color: Colors.transparent,
      width: double.infinity,
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: widget.maxHeight, // Constrain height
          // Pyro Ads Hub Banner
          child: AdsBanner(
            tier: tier,
            placementId: widget.placement,
          ),
        ),
      ),
    );
  }
}
