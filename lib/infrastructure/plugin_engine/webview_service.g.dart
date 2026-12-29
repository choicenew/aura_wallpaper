// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webview_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(webViewService)
const webViewServiceProvider = WebViewServiceProvider._();

final class WebViewServiceProvider
    extends $FunctionalProvider<WebViewService, WebViewService, WebViewService>
    with $Provider<WebViewService> {
  const WebViewServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'webViewServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$webViewServiceHash();

  @$internal
  @override
  $ProviderElement<WebViewService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WebViewService create(Ref ref) {
    return webViewService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WebViewService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WebViewService>(value),
    );
  }
}

String _$webViewServiceHash() => r'4fdbea45c55b12e87cefc70ec133eeeadb046c49';
