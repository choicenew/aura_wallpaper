// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'author_feed_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AuthorFeedNotifier)
final authorFeedProvider = AuthorFeedNotifierFamily._();

final class AuthorFeedNotifierProvider
    extends $NotifierProvider<AuthorFeedNotifier, FeedState> {
  AuthorFeedNotifierProvider._(
      {required AuthorFeedNotifierFamily super.from,
      required AuthorFeedArgs super.argument})
      : super(
          retry: null,
          name: r'authorFeedProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authorFeedNotifierHash();

  @override
  String toString() {
    return r'authorFeedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AuthorFeedNotifier create() => AuthorFeedNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AuthorFeedNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$authorFeedNotifierHash() =>
    r'16a943873b15267b645d1a1ae74dd7c45f3aa346';

final class AuthorFeedNotifierFamily extends $Family
    with
        $ClassFamilyOverride<AuthorFeedNotifier, FeedState, FeedState,
            FeedState, AuthorFeedArgs> {
  AuthorFeedNotifierFamily._()
      : super(
          retry: null,
          name: r'authorFeedProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  AuthorFeedNotifierProvider call(
    AuthorFeedArgs arg,
  ) =>
      AuthorFeedNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'authorFeedProvider';
}

abstract class _$AuthorFeedNotifier extends $Notifier<FeedState> {
  late final _$args = ref.$arg as AuthorFeedArgs;
  AuthorFeedArgs get arg => _$args;

  FeedState build(
    AuthorFeedArgs arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FeedState, FeedState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<FeedState, FeedState>, FeedState, Object?, Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
