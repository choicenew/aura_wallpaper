import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magma_ads_package/magma.dart' as magma;

import '../../domain/engine/engine_provider.dart';
import '../../domain/engine/algorithm_types.dart'; // For AdTrafficTier

/// Bridging Service: Listens to Aura Engine -> Updates Magma Strategy
class MagmaBridgeService {
  final Ref _ref;

  MagmaBridgeService(this._ref);

  void initialize() {
    debugPrint("[MagmaBridge] Initializing Bridge Service...");
    final engine = _ref.read(auraMasterEngineProvider);

    engine.onAdStrategyChanged.listen((pyroTier) {
      _handleStrategyUpdate(pyroTier);
    });
  }

  void _handleStrategyUpdate(AdTrafficTier pyroTier) {
    magma.AdTrafficTier magmaTier;

    switch (pyroTier) {
      case AdTrafficTier.tier1:
        magmaTier = magma.AdTrafficTier.tier1;
        break;
      case AdTrafficTier.tier2:
        magmaTier = magma.AdTrafficTier.tier2;
        break;
      case AdTrafficTier.tier3:
        magmaTier = magma.AdTrafficTier.tier3;
        break;
      case AdTrafficTier.tier4:
        magmaTier = magma.AdTrafficTier.tier4;
        break;
      case AdTrafficTier.tier5:
        magmaTier = magma.AdTrafficTier.tier5;
        break;
      case AdTrafficTier.none:
        magmaTier = magma.AdTrafficTier.none;
        break;
    }

    debugPrint(
        "[MagmaBridge] Strategy Updated: $magmaTier (Source: AuraMasterEngine)");
    _ref.read(magma.magmaProvider.notifier).setStrategy(magmaTier);
  }
}

final magmaBridgeServiceProvider = Provider((ref) => MagmaBridgeService(ref));
