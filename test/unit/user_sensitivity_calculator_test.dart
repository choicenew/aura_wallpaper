import 'package:flutter_test/flutter_test.dart';
import 'package:aura_wallpaper/domain/models/interaction_flow.dart';
import 'package:aura_wallpaper/data/services/user_profiling_service.dart';

void main() {
  group('UserSensitivityCalculator Tests', () {
    const testKeywords = {'nsfw', 'r18', 'bikini', 'swimsuit'};

    test('Should return 0 score for neutral content', () {
      final flow = InteractionFlow(
        flowId: '1',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w1',
        sourceProviderId: 'test',
        sourceTags: ['landscape', 'nature', 'blue'],
        intent: InteractionIntent.viewDetail,
        viewDurationMillis: 5000,
      );

      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 0.0);
    });

    test('Should return base score (1.0) for sensitive content glance (<5s)',
        () {
      final flow = InteractionFlow(
        flowId: '2',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w2',
        sourceProviderId: 'test',
        sourceTags: ['anime', 'nsfw', 'girl'],
        intent: InteractionIntent.viewDetail,
        viewDurationMillis: 3000, // 3s
      );

      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 1.0);
    });

    test('Should include duration bonus for sensitive content (>5s)', () {
      final flow = InteractionFlow(
        flowId: '3',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w3',
        sourceProviderId: 'test',
        sourceTags: ['r18'],
        intent: InteractionIntent.viewDetail,
        viewDurationMillis: 6000, // 6s (>5s)
      );

      // Base 1.0 + Time 2.0 = 3.0
      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 3.0);
    });

    test('Should include deep read bonus for sensitive content (>10s)', () {
      final flow = InteractionFlow(
        flowId: '4',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w4',
        sourceProviderId: 'test',
        sourceTags: ['r18'],
        intent: InteractionIntent.viewDetail,
        viewDurationMillis: 12000, // 12s (>10s)
      );

      // Base 1.0 + Time(>5) 2.0 + Time(>10) 3.0 = 6.0
      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 6.0);
    });

    test('Should include Inspect bonus (Intent = Inspect)', () {
      final flow = InteractionFlow(
        flowId: '5',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w5',
        sourceProviderId: 'test',
        sourceTags: ['bikini'],
        intent: InteractionIntent.inspect, // Zooming in
        viewDurationMillis: 4000, // Short view but zoomed
      );

      // Base 1.0 + Intent 5.0 = 6.0
      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 6.0);
    });

    test('Should include Action bonus (Download)', () {
      final flow = InteractionFlow(
        flowId: '6',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w6',
        sourceProviderId: 'test',
        sourceTags: ['swimsuit'],
        intent: InteractionIntent.viewDetail,
        isDownloaded: true, // Downloaded
        viewDurationMillis: 1000,
      );

      // Base 1.0 + Action 10.0 = 11.0
      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 11.0);
    });

    test('Combined High Impact Scenario', () {
      final flow = InteractionFlow(
        flowId: '7',
        timestamp: DateTime.now(),
        sourceWallpaperId: 'w7',
        sourceProviderId: 'test',
        sourceTags: ['nsfw'],
        intent: InteractionIntent.inspect, // +5
        isDownloaded: true, // +10
        viewDurationMillis: 15000, // >10s -> +2 +3 = +5
      );

      // Base 1.0 + Time 5.0 + Intent 5.0 + Action 10.0 = 21.0
      final score = UserSensitivityCalculator.calculateInteractionScore(flow,
          sensitiveKeywords: testKeywords);
      expect(score, 21.0);
    });

    test('Level Thresholds', () {
      // 0 -> 1 (Threshold > 10)
      expect(UserSensitivityCalculator.determineLevel(0, 5.0), 0);
      expect(UserSensitivityCalculator.determineLevel(0, 11.0), 1);

      // 1 -> 2 (Threshold > 50)
      expect(UserSensitivityCalculator.determineLevel(1, 40.0), 1);
      expect(UserSensitivityCalculator.determineLevel(1, 51.0), 2);

      // 2 -> 3 (Seeker, Threshold > 200)
      expect(UserSensitivityCalculator.determineLevel(2, 201.0), 3);

      // 3 -> 4 (Fan, Threshold > 500)
      expect(UserSensitivityCalculator.determineLevel(3, 501.0), 4);

      // 4 -> 5 (Extreme, Threshold > 1000)
      expect(UserSensitivityCalculator.determineLevel(4, 1001.0), 5);
    });
  });
}
