// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'strategy_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(strategyService)
final strategyServiceProvider = StrategyServiceProvider._();

final class StrategyServiceProvider extends $FunctionalProvider<StrategyService,
    StrategyService, StrategyService> with $Provider<StrategyService> {
  StrategyServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'strategyServiceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$strategyServiceHash();

  @$internal
  @override
  $ProviderElement<StrategyService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StrategyService create(Ref ref) {
    return strategyService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StrategyService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StrategyService>(value),
    );
  }
}

String _$strategyServiceHash() => r'1109eeeae19c04f2bf6771e3e3c007e1cd0ac706';
