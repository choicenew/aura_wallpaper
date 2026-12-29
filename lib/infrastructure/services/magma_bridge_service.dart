import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_protocol/pyro_ads_protocol.dart';

import '../../domain/engine/engine_provider.dart';

/// Tracks the active [AdTrafficTier] emitted by AuraMasterEngine.
class ActiveAdTierNotifier extends Notifier<AdTrafficTier> {
  @override
  AdTrafficTier build() => AdTrafficTier.tier1;

  void setTier(AdTrafficTier tier) {
    if (state != tier) {
      state = tier;
    }
  }
}

final activeAdTierProvider =
    NotifierProvider<ActiveAdTierNotifier, AdTrafficTier>(
  ActiveAdTierNotifier.new,
);

/// Bridging Service: Listens to Aura Engine -> Updates active AdTrafficTier strategy
class MagmaBridgeService {
  final Ref _ref;
  StreamSubscription<dynamic>? _subscription;

  MagmaBridgeService(this._ref);

  void initialize() {
    debugPrint('[MagmaBridge] Initializing Bridge Service...');
    _subscription?.cancel();
    final engine = _ref.read(auraMasterEngineProvider);

    _subscription = engine.onAdStrategyChanged.listen((pyroTier) {
      _handleStrategyUpdate(pyroTier);
    });
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  void _handleStrategyUpdate(Object? pyroTier) {
    final targetTier = _mapToAdsTier(pyroTier);

    debugPrint(
      '[MagmaBridge] Strategy Updated: $targetTier (Source: AuraMasterEngine)',
    );
    _ref.read(activeAdTierProvider.notifier).setTier(targetTier);
  }

  AdTrafficTier _mapToAdsTier(Object? pyroTier) {
    if (pyroTier is AdTrafficTier) return pyroTier;

    final name = pyroTier is Enum
        ? pyroTier.name
        : pyroTier?.toString().split('.').last;

    return AdTrafficTier.values.firstWhere(
      (tier) => tier.name == name,
      orElse: () => AdTrafficTier.none,
    );
  }
}

final magmaBridgeServiceProvider = Provider((ref) {
  final service = MagmaBridgeService(ref);
  ref.onDispose(service.dispose);
  return service;
});
