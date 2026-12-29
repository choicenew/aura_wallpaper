// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hetu_plugin_executor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Hetu 插件执行�?/// 使用 Riverpod 3 代码生成，自动创�?Provider

@ProviderFor(pluginExecutor)
const pluginExecutorProvider = PluginExecutorProvider._();

/// Hetu 插件执行�?/// 使用 Riverpod 3 代码生成，自动创�?Provider

final class PluginExecutorProvider extends $FunctionalProvider<IPluginExecutor,
    IPluginExecutor, IPluginExecutor> with $Provider<IPluginExecutor> {
  /// Hetu 插件执行�?  /// 使用 Riverpod 3 代码生成，自动创�?Provider
  const PluginExecutorProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pluginExecutorProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pluginExecutorHash();

  @$internal
  @override
  $ProviderElement<IPluginExecutor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IPluginExecutor create(Ref ref) {
    return pluginExecutor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IPluginExecutor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IPluginExecutor>(value),
    );
  }
}

String _$pluginExecutorHash() => r'107da1eb4a261244ab6b502d20d7b9e92dfeb00f';
