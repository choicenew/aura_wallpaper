import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/followed_author.dart';

// Provider removed to avoid conflict with isar_service.dart

abstract class FollowedAuthorRepository {
  Future<void> followAuthor(FollowedAuthor author);
  Future<void> unfollowAuthor(String authorName);
  Future<bool> isFollowing(String authorName);
  Future<List<FollowedAuthor>> getFollowedAuthors();
}
