import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:aura_wallpaper/data/services/pyro_config_loader.dart';
import 'package:aura_wallpaper/domain/engine/algorithm_types.dart';
import 'dart:convert';

// Annotate to generate mock
@GenerateMocks([http.Client])
import 'pyro_config_loader_test.mocks.dart';

void main() {
  late MockClient mockClient;
  late PyroConfigLoader loader;

  setUp(() {
    mockClient = MockClient();
    loader = PyroConfigLoader(client: mockClient);
  });

  group('PyroConfigLoader Tests', () {
    const safetyUrl = "https://example.com/safety.json";
    const resonanceUrl = "https://example.com/resonance.json";

    test('fetchSafetyConfig returns parsed config on success', () async {
      final jsonResponse = {
        "blacklist": ["bad", "evil"],
        "mapping": {"death": "peace"},
        "version": "1.0"
      };

      when(mockClient.get(Uri.parse(safetyUrl))).thenAnswer(
          (_) async => http.Response(json.encode(jsonResponse), 200));

      final config = await loader.fetchSafetyConfig(safetyUrl);

      expect(config.blacklist, contains("bad"));
      expect(config.mapping["death"], equals("peace"));
      verify(mockClient.get(Uri.parse(safetyUrl))).called(1);
    });

    test('fetchSafetyConfig returns empty config on 404', () async {
      when(mockClient.get(Uri.parse(safetyUrl)))
          .thenAnswer((_) async => http.Response("Not Found", 404));

      final config = await loader.fetchSafetyConfig(safetyUrl);

      expect(config.blacklist, isEmpty); // Should match SafetyConfig.empty
      expect(config.mapping, isEmpty);
    });

    test('fetchSafetyConfig returns empty config on exception', () async {
      when(mockClient.get(Uri.parse(safetyUrl))).thenThrow(Exception("BOOM"));

      final config = await loader.fetchSafetyConfig(safetyUrl);

      expect(config.blacklist, isEmpty);
    });

    test('fetchResonanceConfig returns parsed config on success', () async {
      final jsonResponse = {
        "demographicRules": {
          "male": ["cars"]
        },
        "ageRules": {},
        "weatherRules": {},
        "environmentRules": {},
        "therapyRules": {}
      };

      when(mockClient.get(Uri.parse(resonanceUrl))).thenAnswer(
          (_) async => http.Response(json.encode(jsonResponse), 200));

      final config = await loader.fetchResonanceConfig(resonanceUrl);

      expect(config, isNotNull);
      expect(config!.demographicRules["male"], contains("cars"));
    });

    test('fetchResonanceConfig returns null on failure', () async {
      when(mockClient.get(Uri.parse(resonanceUrl)))
          .thenAnswer((_) async => http.Response("Error", 500));

      final config = await loader.fetchResonanceConfig(resonanceUrl);

      expect(config, isNull);
    });
  });
}
