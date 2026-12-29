import 'package:isar_community/isar.dart';

part 'user_profile_entity.g.dart';

@collection
class UserProfileEntity {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String userId = 'primary_user';

  // 0-5 Scale
  int sensitivityLevel = 0; // Default 0 (Pure)

  // Internal Score for leveling logic
  double sensitivityScore = 0.0;

  DateTime lastLevelUpdate = DateTime.now();

  // Future expansion:
  // List<String> interestTags = [];
}
