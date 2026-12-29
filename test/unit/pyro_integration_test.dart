// test/integration/pyro_integration_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:aura_wallpaper/domain/engine/aura_master_engine.dart';
import 'package:aura_wallpaper/domain/engine/algorithm_types.dart';
import 'package:aura_wallpaper/data/services/weather_service.dart';
import 'package:aura_wallpaper/data/services/user_behavior_service.dart';
import 'package:aura_wallpaper/data/services/analytics_service.dart';
import 'package:aura_wallpaper/data/services/wallpaper_remote_config_service.dart';
import 'package:aura_wallpaper/data/services/fcm_service.dart';
import 'package:aura_wallpaper/data/services/user_profiling_service.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/entities/plugin.dart';
import 'package:aura_wallpaper/domain/repository/followed_author_repository.dart';
import 'package:aura_wallpaper/data/services/pyro_config_loader.dart';
import 'package:pyro_engine/pyro_engine.dart' hide Decision; // For SafetyConfig

// Generate Mocks
@GenerateNiceMocks([
  MockSpec<WeatherService>(),
  MockSpec<UserBehaviorService>(),
  MockSpec<AnalyticsService>(),
  MockSpec<WallpaperRemoteConfigService>(),
  MockSpec<FCMService>(),
  MockSpec<IHistoryService>(),
  MockSpec<IConfigService>(),
  MockSpec<IPluginService>(),
  MockSpec<UserProfilingService>(),
  MockSpec<FollowedAuthorRepository>(),
])
import 'pyro_integration_test.mocks.dart';
// import 'package:aura_wallpaper/test_helper_mocks.mocks.dart';

void main() {
  group('AuraMasterEngine Integration with Pyro Engine', () {
    late AuraMasterEngine engine;
    late MockWeatherService mockWeather;
    late MockUserBehaviorService mockBehavior;
    late MockAnalyticsService mockAnalytics;
    late MockWallpaperRemoteConfigService mockRemoteConfig;
    late MockFCMService mockFcm;
    late MockIHistoryService mockHistory;
    late MockIConfigService mockConfig;
    late MockIPluginService mockPlugin;
    late MockUserProfilingService mockProfiling;
    late MockFollowedAuthorRepository mockFollowedRepo;

    setUp(() {
      mockWeather = MockWeatherService();
      mockBehavior = MockUserBehaviorService();
      mockAnalytics = MockAnalyticsService();
      mockRemoteConfig = MockWallpaperRemoteConfigService();
      mockFcm = MockFCMService();
      mockHistory = MockIHistoryService();
      mockConfig = MockIConfigService();
      mockPlugin = MockIPluginService();
      mockProfiling = MockUserProfilingService();
      mockFollowedRepo = MockFollowedAuthorRepository();

      // Setup default mock returns to prevent null errors
      when(mockBehavior.getMetrics())
          .thenAnswer((_) async => UserBehaviorMetrics(
                rapidSwitchCount: 0,
                externalActivitySignal: 0,
                sessionDurationSeconds: 100,
                averageAttentionScore: 0.5,
              ));

      when(mockWeather.fetchCurrentWeather(lat: 0, lng: 0))
          .thenAnswer((_) async => AtmosphereState(
              temperature: 20,
              apparentTemp: 20,
              humidity: 50,
              pressure: 1000,
              windSpeed: 0,
              windGusts: 0,
              visibility: 10000,
              uvIndex: 0,
              cloudCover: 0,
              weatherCode: 0, // Clear
              isDay: true));

      when(mockHistory.getRawTagScores())
          .thenAnswer((_) async => {'nature': 100.0, 'tech': 50.0});
      when(mockHistory.getDislikedTags()).thenAnswer((_) async => []);
      when(mockHistory.getSkippedTags()).thenAnswer((_) async => []);
      when(mockHistory.getCachedMemories()).thenAnswer((_) async => []);
      when(mockFollowedRepo.getFollowedAuthors()).thenAnswer((_) async => []);

      when(mockConfig.getUserConfig())
          .thenAnswer((_) async => UserConfig(gender: 'male', age: 25));
      when(mockPlugin.getActivePlugins()).thenAnswer((_) async => [
            PluginEntity(
                identifier: 'test_source',
                name: 'Test',
                type: 'Source',
                path: '',
                isEnabled: true,
                version: '1.0')
          ]);

      when(mockProfiling.currentLevel).thenReturn(0);

      // Mock RemoteConfig values
      when(mockRemoteConfig.memoryRecallBaseProbability).thenReturn(0.0);
      when(mockRemoteConfig.followedAuthorBaseProbability).thenReturn(0.0);

      // Manual Mock for ConfigLoader to avoid regenerating files
      final mockLoader = MockPyroConfigLoader();

      engine = AuraMasterEngine(
        mockWeather,
        mockBehavior,
        mockAnalytics,
        mockRemoteConfig,
        mockFcm,
        mockHistory,
        mockConfig,
        mockPlugin,
        mockProfiling,
        mockFollowedRepo,
        mockLoader,
      );
    });

    test('generateFeed returns decisions via Pyro Engine delegation', () async {
      // Act
      final feed = await engine.generateFeed(5);

      // Assert
      expect(feed, isNotEmpty);
      expect(feed.length, 5);

      // Check if decisions are of type FETCH (default)
      // If Pyro Engine is working, Resonance should weight 'nature' (100) higher than 'tech' (50)
      // So detailed analysis of the feed content verifies algorithm logic.
      for (var decision in feed) {
        // We handle Ad slots logic in engine; if no ads configured (or mock ads), we might get content.
        // In our mock, Pacing might trigger ads?
        // Let's verify we got Decision objects.
        expect(decision, isA<Decision>());
        print(
            'Decision: ${decision.type} - ${decision.query ?? decision.reason}');
      }
    });
  });
}

class MockPyroConfigLoader extends Mock implements PyroConfigLoader {
  @override
  Future<SafetyConfig> fetchSafetyConfig(String? url) =>
      super.noSuchMethod(Invocation.method(#fetchSafetyConfig, [url]),
          returnValue: Future.value(SafetyConfig.empty),
          returnValueForMissingStub: Future.value(SafetyConfig.empty));

  @override
  Future<ResonanceConfig?> fetchResonanceConfig(String? url) =>
      super.noSuchMethod(Invocation.method(#fetchResonanceConfig, [url]),
          returnValue: Future.value(null),
          returnValueForMissingStub: Future.value(null));
}
