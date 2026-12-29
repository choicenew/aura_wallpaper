// lib/data/services/analytics_service.dart

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AnalyticsService {
  final FirebaseAnalytics? _analytics;

  AnalyticsService() : _analytics = _tryGetAnalytics();

  static FirebaseAnalytics? _tryGetAnalytics() {
    try {
      return FirebaseAnalytics.instance;
    } catch (e) {
      print('⚠️ Firebase Analytics not available: $e');
      return null;
    }
  }

  // 1. Initialize Shadow Account
  Future<void> init() async {
    if (_analytics == null) {
      print('⚠️ Skipping Analytics init - Firebase not configured');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('shadow_user_id');

    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await prefs.setString('shadow_user_id', deviceId);
      await _analytics!.logEvent(name: 'new_device_activated');
    }

    await _analytics!.setUserId(id: deviceId);
    print("Analytics initialized with Shadow ID: $deviceId");
  }

  // 2. Report User Profile
  Future<void> syncUserProfile({
    required String topInterestTag,
    required bool isVip,
    required String activityLevel,
  }) async {
    if (_analytics == null) return;

    await _analytics?.setUserProperty(
        name: 'top_interest', value: topInterestTag);
    await _analytics?.setUserProperty(name: 'is_vip', value: isVip.toString());
    await _analytics?.setUserProperty(
        name: 'activity_level', value: activityLevel);
  }

  // 3. Report Conversion
  Future<void> logConversion(String tag, String sourcePluginId) async {
    if (_analytics == null) return;

    await _analytics?.logEvent(
      name: 'wallpaper_conversion',
      parameters: {
        'action_type': 'set_wallpaper',
        'tag_category': tag,
        'source': sourcePluginId,
      },
    );
  }

  // 4. Report Algorithm Feedback
  Future<void> logAlgoFeedback({
    required String algoMode,
    required bool positive,
  }) async {
    if (_analytics == null) return;

    await _analytics?.logEvent(
      name: 'algo_feedback',
      parameters: {
        'mode': algoMode,
        'result': positive ? 'positive' : 'negative',
      },
    );
  }
}
