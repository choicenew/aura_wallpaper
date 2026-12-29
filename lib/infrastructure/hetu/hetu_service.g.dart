// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hetu_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(hetuService)
const hetuServiceProvider = HetuServiceProvider._();

final class HetuServiceProvider
    extends $FunctionalProvider<HetuService, HetuService, HetuService>
    with $Provider<HetuService> {
  const HetuServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'hetuServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$hetuServiceHash();

  @$internal
  @override
  $ProviderElement<HetuService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HetuService create(Ref ref) {
    return hetuService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HetuService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HetuService>(value),
    );
  }
}

String _$hetuServiceHash() => r'f85866d43259757cb4f88d5109e57c629172cae4';
