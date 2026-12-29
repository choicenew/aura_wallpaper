import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/entities/followed_author.dart';
import 'package:aura_wallpaper/presentation/author/author_feed_page.dart';

// Provider to fetch followed authors
final followedAuthorsProvider =
    FutureProvider.autoDispose<List<FollowedAuthor>>((ref) async {
  final repo = ref.watch(followedAuthorRepositoryProvider);
  return repo.getFollowedAuthors();
});

class FollowingListPage extends ConsumerWidget {
  const FollowingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authorsAsync = ref.watch(followedAuthorsProvider);

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Assumed to be used in a TabView with background
      body: authorsAsync.when(
        data: (authors) {
          if (authors.isEmpty) {
            return const Center(
              child: Text('You are not following anyone yet.',
                  style: TextStyle(color: Colors.white70)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 10, bottom: 80),
            itemCount: authors.length,
            itemBuilder: (context, index) {
              final author = authors[index];
              return _AuthorListItem(author: author);
            },
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (err, stack) => Center(
            child:
                Text('Error: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }
}

class _AuthorListItem extends ConsumerWidget {
  final FollowedAuthor author;

  const _AuthorListItem({required this.author});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.grey[800],
        backgroundImage:
            author.profileImageUrl != null && author.profileImageUrl!.isNotEmpty
                ? NetworkImage(author.profileImageUrl!)
                : null,
        child: (author.profileImageUrl == null || author.profileImageUrl == '')
            ? Text(author.authorName[0].toUpperCase(),
                style: const TextStyle(color: Colors.white))
            : null,
      ),
      title: Text(
        author.authorName,
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        author.sourceId, // Maybe format this to be cleaner? e.g. "ArtStation"
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close, color: Colors.white38),
        onPressed: () async {
          // Unfollow confirmation?
          await ref
              .read(followedAuthorRepositoryProvider)
              .unfollowAuthor(author.authorName);
          ref.refresh(followedAuthorsProvider);
        },
      ),
      onTap: () {
        // Navigate to Author Feed
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AuthorFeedPage(
              authorName: author.authorName,
              sourceId: author.sourceId,
              initialAvatarUrl: author.profileImageUrl,
            ),
          ),
        );
      },
    );
  }
}
