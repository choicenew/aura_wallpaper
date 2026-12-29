// lib/data/services/fcm_service.dart

import 'package:firebase_messaging/firebase_messaging.dart';

class FCMService {
  final _fcm = FirebaseMessaging.instance;
  String? _currentSubscribedTopic;

  Future<void> init() async {
    await _fcm.requestPermission();
  }

  Future<void> updateInterestSubscription(String topTag) async {
    if (_currentSubscribedTopic == topTag) return;

    if (_currentSubscribedTopic != null) {
      await _fcm.unsubscribeFromTopic(_sanitizeTopic(_currentSubscribedTopic!));
    }

    String newTopic = _sanitizeTopic(topTag);
    if (newTopic.isNotEmpty) {
      await _fcm.subscribeToTopic(newTopic);
      _currentSubscribedTopic = topTag;
      print("FCM: Switched subscription to topic [$newTopic]");
    }
  }

  String _sanitizeTopic(String tag) {
    return tag.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
  }
}
