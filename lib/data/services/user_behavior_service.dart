import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/domain/engine/algorithm_types.dart';
import '../../domain/models/interaction_flow.dart';
import 'package:isar_community/isar.dart';
import '../local/isar_service.dart';
import '../models/user_interaction_entity.dart';

final userBehaviorServiceProvider = Provider<UserBehaviorService>((ref) {
  final isar = ref.watch(isarInstanceProvider);
  return UserBehaviorService(isar);
});

class UserBehaviorService {
  final Isar _isar;

  UserBehaviorService(this._isar);

  // In-memory cache
  final List<DateTime> _unlockTimestamps = [];
  final List<DateTime> _switchTimestamps = [];
  DateTime _sessionStartTime = DateTime.now();

  void logScreenOn() {
    final now = DateTime.now();
    _cleanOldData(now);
    _unlockTimestamps.add(now);
    if (now.difference(_sessionStartTime).inMinutes > 30) {
      _sessionStartTime =
          now; // Reset session if gap is large, simplified logic
    }
  }

  void logSwitch() {
    final now = DateTime.now();
    _cleanOldData(now);
    _switchTimestamps.add(now);
  }

  final List<InteractionFlow> _recentFlows = [];

  Future<void> trackFlow(InteractionFlow flow) async {
    _recentFlows.add(flow);
    // Keep only last 100 to prevent memory leak
    if (_recentFlows.length > 100) {
      _recentFlows.removeAt(0);
    }

    // Persist to Isar
    final entity = UserInteractionEntity()
      ..flowId = flow.flowId
      ..timestamp = flow.timestamp
      ..sourceWallpaperId = flow.sourceWallpaperId
      ..sourceProviderId = flow.sourceProviderId
      ..sourceTags = flow.sourceTags
      ..sourceAuthorName = flow.sourceAuthorName
      ..intent = flow.intent.name // Enum to String
      ..targetAuthorName = flow.targetAuthorName
      ..targetEntityId = flow.targetEntityId
      ..isFollowedAuthor = flow.isFollowedAuthor
      ..isDownloaded = flow.isDownloaded
      ..viewDurationMillis = flow.viewDurationMillis
      ..isSynced = false;

    try {
      await _isar.writeTxn(() async {
        await _isar.userInteractionEntitys.put(entity);
      });
      debugPrint(
          "[BehaviorService] Persisted Flow: ${flow.intent} (ID: ${flow.flowId})");
    } catch (e) {
      debugPrint("[BehaviorService] Failed to persist flow: $e");
    }

    // Debug output for verification
    debugPrint(
        "[BehaviorService] Tracked Flow: Source[${flow.sourceProviderId}] -> Intent[${flow.intent}] -> Target[${flow.targetAuthorName ?? 'N/A'}]");
  }

  List<InteractionFlow> getRecentFlows() => List.unmodifiable(_recentFlows);

  void logDislike() {
    // Placeholder: In real app, send to analytics or updating weighting
    debugPrint("User Disliked Content");
  }

  void _cleanOldData(DateTime now) {
    _unlockTimestamps.removeWhere((t) => now.difference(t).inHours >= 1);
    _switchTimestamps.removeWhere((t) => now.difference(t).inMinutes >= 5);
  }

  Future<UserBehaviorMetrics> getMetrics() async {
    final now = DateTime.now();
    _cleanOldData(now);

    final rapidSwitchCount =
        _switchTimestamps.where((t) => now.difference(t).inMinutes < 1).length;

    final externalActivitySignal = _unlockTimestamps.length;
    final sessionDuration = now.difference(_sessionStartTime).inSeconds;

    return UserBehaviorMetrics(
      rapidSwitchCount: rapidSwitchCount,
      externalActivitySignal: externalActivitySignal,
      sessionDurationSeconds: sessionDuration,
    );
  }

  bool isHighActivity() {
    return _unlockTimestamps.length > 10;
  }

  String getActivityLevel() {
    if (_unlockTimestamps.length > 20) return 'high';
    if (_unlockTimestamps.length > 5) return 'mid';
    return 'low';
  }
}
