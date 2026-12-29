// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'strategy_provider_adapter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 策略提供者适配�?/// 使用 Riverpod 3 代码生成，自动创�?Provider
///
/// 这个适配器将 StrategyService 包装�?IStrategyProvider 接口

@ProviderFor(strategyProvider)
const strategyProviderProvider = StrategyProviderProvider._();

/// 策略提供者适配�?/// 使用 Riverpod 3 代码生成，自动创�?Provider
///
/// 这个适配器将 StrategyService 包装�?IStrategyProvider 接口

final class StrategyProviderProvider extends $FunctionalProvider<
    IStrategyProvider,
    IStrategyProvider,
    IStrategyProvider> with $Provider<IStrategyProvider> {
  /// 策略提供者适配�?  /// 使用 Riverpod 3 代码生成，自动创�?Provider
  ///
  /// 这个适配器将 StrategyService 包装�?IStrategyProvider 接口
  const StrategyProviderProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'strategyProviderProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$strategyProviderHash();

  @$internal
  @override
  $ProviderElement<IStrategyProvider> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IStrategyProvider create(Ref ref) {
    return strategyProvider(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IStrategyProvider value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IStrategyProvider>(value),
    );
  }
}

String _$strategyProviderHash() => r'b2b1c1fcdd165a3839a345530a356db4fffe2149';
