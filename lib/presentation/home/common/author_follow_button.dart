import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/entities/followed_author.dart';
import 'package:aura_wallpaper/domain/repository/followed_author_repository.dart';

class AuthorFollowButton extends ConsumerStatefulWidget {
  final String authorName;
  final String sourceId;
  final String? authorAvatar;

  const AuthorFollowButton({
    super.key,
    required this.authorName,
    required this.sourceId,
    this.authorAvatar,
  });

  @override
  ConsumerState<AuthorFollowButton> createState() => _AuthorFollowButtonState();
}

class _AuthorFollowButtonState extends ConsumerState<AuthorFollowButton> {
  bool isFollowing = false;

  @override
  void initState() {
    super.initState();
    _checkFollowingStatus();
  }

  Future<void> _checkFollowingStatus() async {
    final isFollowed = await ref
        .read(followedAuthorRepositoryProvider)
        .isFollowing(widget.authorName);
    if (mounted) {
      setState(() {
        isFollowing = isFollowed;
      });
    }
  }

  Future<void> _toggleFollow() async {
    final repo = ref.read(followedAuthorRepositoryProvider);
    if (isFollowing) {
      await repo.unfollowAuthor(widget.authorName);
    } else {
      final author = FollowedAuthor()
        ..authorName = widget.authorName
        ..sourceId = widget.sourceId
        ..profileImageUrl = widget.authorAvatar
        ..followedAt = DateTime.now();
      await repo.followAuthor(author);
    }
    await _checkFollowingStatus();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFollowing
              ? 'Followed ${widget.authorName}'
              : 'Unfollowed ${widget.authorName}'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFollow,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isFollowing ? Colors.grey.withOpacity(0.5) : Colors.red,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isFollowing ? Colors.white54 : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          isFollowing ? 'Following' : 'Follow',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
