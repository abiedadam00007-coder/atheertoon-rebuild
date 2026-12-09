import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../theme/app_colors.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final posts = context.read<ManhwaRepository>().getCommunityPosts();

    return Scaffold(
      appBar: AppBar(title: const Text('المجتمع والنقاشات')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final post = posts[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: c.primary.withValues(alpha: 0.25),
                        child: Text(post.authorName[0]),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.authorName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              '${post.authorBadge} • ${post.timeAgo}',
                              style: TextStyle(fontSize: 11, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(post.category, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    post.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.body,
                    style: TextStyle(color: c.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.favorite_border, size: 17, color: c.textSecondary),
                      const SizedBox(width: 4),
                      Text('${post.likesCount}', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                      const SizedBox(width: 16),
                      Icon(Icons.chat_bubble_outline, size: 17, color: c.textSecondary),
                      const SizedBox(width: 4),
                      Text('${post.commentsCount}', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
