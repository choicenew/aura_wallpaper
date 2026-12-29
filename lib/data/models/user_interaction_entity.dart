import 'package:isar_community/isar.dart';
import '../../domain/models/interaction_flow.dart'; // For enum if needed, or simple string

part 'user_interaction_entity.g.dart';

@collection
class UserInteractionEntity {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String flowId;

  late DateTime timestamp;

  late String sourceWallpaperId;
  late String sourceProviderId;

  late List<String> sourceTags;
  String? sourceAuthorName;

  @Index()
  late String intent; // Stored as String

  String? targetAuthorName;
  String? targetEntityId;

  // Metrics
  bool isFollowedAuthor = false;
  bool isDownloaded = false;
  int viewDurationMillis = 0;

  // Sync Status
  @Index()
  bool isSynced = false;
}
