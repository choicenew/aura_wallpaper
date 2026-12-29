// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pluginManager)
const pluginManagerProvider = PluginManagerProvider._();

final class PluginManagerProvider
    extends $FunctionalProvider<PluginManager, PluginManager, PluginManager>
    with $Provider<PluginManager> {
  const PluginManagerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pluginManagerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pluginManagerHash();

  @$internal
  @override
  $ProviderElement<PluginManager> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PluginManager create(Ref ref) {
    return pluginManager(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PluginManager value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PluginManager>(value),
    );
  }
}

String _$pluginManagerHash() => r'7a2aac004731668364305b23c4531e6407fbe184';
