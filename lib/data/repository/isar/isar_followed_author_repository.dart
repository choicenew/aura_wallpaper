import 'package:aura_wallpaper/domain/entities/followed_author.dart';
import 'package:isar_community/isar.dart';

import 'package:aura_wallpaper/domain/repository/followed_author_repository.dart';

class IsarFollowedAuthorRepository implements FollowedAuthorRepository {
  final Isar _isar;

  IsarFollowedAuthorRepository(this._isar);

  @override
  Future<void> followAuthor(FollowedAuthor author) async {
    await _isar.writeTxn(() async {
      await _isar.followedAuthors.put(author);
    });
  }

  @override
  Future<void> unfollowAuthor(String authorName) async {
    await _isar.writeTxn(() async {
      await _isar.followedAuthors
          .filter()
          .authorNameEqualTo(authorName)
          .deleteAll();
    });
  }

  @override
  Future<bool> isFollowing(String authorName) async {
    final count = await _isar.followedAuthors
        .filter()
        .authorNameEqualTo(authorName)
        .count();
    return count > 0;
  }

  @override
  Future<List<FollowedAuthor>> getFollowedAuthors() async {
    return await _isar.followedAuthors.where().findAll();
  }
}
