import 'package:isar_community/isar.dart';

part 'followed_author.g.dart';

@collection
class FollowedAuthor {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String authorName; // Unique identifier (e.g., "jeremycohen")

  late String
      sourceId; // The plugin source ID (e.g., "official.source.artstation_html")

  String? profileImageUrl; // Optional: Author's avatar
  String? profileUrl; // Optional: Link to their profile page

  late DateTime followedAt;

  // Sample images to show in the "Followed Authors" list cover
  List<String>? sampleImages;
}
