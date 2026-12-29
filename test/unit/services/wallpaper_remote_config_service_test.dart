import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:aura_wallpaper/data/services/wallpaper_remote_config_service.dart';
import 'package:pyro_config_remote/pyro_config_remote.dart';

// Generate Mock for AuraRemoteConfig
@GenerateNiceMocks([MockSpec<AuraRemoteConfig>()])
import 'wallpaper_remote_config_service_test.mocks.dart';

void main() {
  group('WallpaperRemoteConfigService', () {
    late MockAuraRemoteConfig mockRemote;
    late WallpaperRemoteConfigService service;

    setUp(() {
      mockRemote = MockAuraRemoteConfig();
      // Inject the mock
      service = WallpaperRemoteConfigService(override: mockRemote);
    });

    test('should initialize inner remote config', () async {
      when(mockRemote.init()).thenAnswer((_) async {});
      await service.init();
      verify(mockRemote.init()).called(1);
    });

    test('should delegate getters to AuraRemoteConfig', () {
      // Setup mock returns
      when(mockRemote.getDouble('algo_params', 'base_entropy')).thenReturn(0.5);
      when(mockRemote.getInt('ad_strategy', 'ad_interval_base')).thenReturn(20);
      when(mockRemote.getString('ad_ids', 'banner_id'))
          .thenReturn('test_banner');

      // Verify delegation
      expect(service.baseEntropy, 0.5);
      expect(service.adIntervalBase, 20);
      expect(service.bannerAdId, 'test_banner');

      // Verify calls
      verify(mockRemote.getDouble('algo_params', 'base_entropy')).called(1);
    });

    test('shouldShowBanner returns correct boolean from placement_rules', () {
      // Mock getSection behavior
      when(mockRemote.getSection('placement_rules')).thenReturn({
        'specific_place': false,
        'other_place': true,
      });
      when(mockRemote.getBool('placement_rules', 'show_banner_default'))
          .thenReturn(true);

      expect(service.shouldShowBanner('specific_place'), false);
      expect(service.shouldShowBanner('other_place'), true);

      // Fallback case (key missing in map)
      expect(service.shouldShowBanner('unknown_place'), true); // mocked default
    });
  });
}
