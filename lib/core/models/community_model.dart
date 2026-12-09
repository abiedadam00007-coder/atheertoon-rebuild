class CommunityPostModel {
  final String id;
  final String authorName;
  final String authorBadge;
  final String category; // 'أخبار المجتمع' | 'نقاش أسبوعي' | 'اقتراح عمل'
  final String title;
  final String body;
  final int likesCount;
  final int commentsCount;
  final String timeAgo;

  const CommunityPostModel({
    required this.id,
    required this.authorName,
    required this.authorBadge,
    required this.category,
    required this.title,
    required this.body,
    required this.likesCount,
    required this.commentsCount,
    required this.timeAgo,
  });
}

class ChatConversationModel {
  final String id;
  final String peerName;
  final String lastMessage;
  final String timeAgo;
  final int unreadCount;
  final bool isOnline;

  const ChatConversationModel({
    required this.id,
    required this.peerName,
    required this.lastMessage,
    required this.timeAgo,
    this.unreadCount = 0,
    this.isOnline = false,
  });
}

class UserListModel {
  final String id;
  final String title;
  final String description;
  final List<String> workIds;
  final bool isPublic;

  const UserListModel({
    required this.id,
    required this.title,
    required this.description,
    required this.workIds,
    this.isPublic = true,
  });
}
