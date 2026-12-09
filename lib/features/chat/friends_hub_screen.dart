import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../theme/app_colors.dart';

class FriendsHubScreen extends StatelessWidget {
  const FriendsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final convs = context.read<ManhwaRepository>().getConversations();

    return Scaffold(
      appBar: AppBar(title: const Text('الدردشة والأصدقاء')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: convs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final conv = convs[i];
          return Card(
            child: ListTile(
              leading: Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: c.primary.withValues(alpha: 0.25),
                    child: Text(conv.peerName[0]),
                  ),
                  if (conv.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: c.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(conv.peerName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(conv.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(conv.timeAgo, style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  if (conv.unreadCount > 0) ...[
                    const SizedBox(height: 4),
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: c.primary,
                      child: Text(
                        '${conv.unreadCount}',
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('فتح محادثة ${conv.peerName}')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
