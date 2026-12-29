// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'strategy_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(strategyService)
const strategyServiceProvider = StrategyServiceProvider._();

final class StrategyServiceProvider extends $FunctionalProvider<StrategyService,
    StrategyService, StrategyService> with $Provider<StrategyService> {
  const StrategyServiceProvider._()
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

String _$strategyServiceHash() => r'c6ba481ea35f2ebe62519e3c127626bd7c60720d';
