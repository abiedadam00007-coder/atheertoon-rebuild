import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String username;
  final String displayName;
  final String bio;
  final bool isVip;
  final int level;
  final int readingMinutes;
  final int chaptersRead;
  final String activeFrame;
  final String activeNameStyle;
  final List<String> badges;

  const UserModel({
    required this.id,
    required this.username,
    required this.displayName,
    required this.bio,
    this.isVip = false,
    this.level = 1,
    this.readingMinutes = 0,
    this.chaptersRead = 0,
    this.activeFrame = 'إطار النخبة الأثيري',
    this.activeNameStyle = 'Cairo Bold',
    this.badges = const ['قارئ شغوف', 'رفيق وميض'],
  });

  static const guest = UserModel(
    id: 'guest_01',
    username: 'atheer_reader',
    displayName: 'قارئ أثير تون',
    bio: 'عاشق للمانهوا والويب تون • وضع المعاينة النظيف',
    isVip: true,
    level: 12,
    readingMinutes: 1480,
    chaptersRead: 342,
  );

  UserModel copyWith({
    String? displayName,
    String? bio,
    String? activeFrame,
    String? activeNameStyle,
  }) {
    return UserModel(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      isVip: isVip,
      level: level,
      readingMinutes: readingMinutes,
      chaptersRead: chaptersRead,
      activeFrame: activeFrame ?? this.activeFrame,
      activeNameStyle: activeNameStyle ?? this.activeNameStyle,
      badges: badges,
    );
  }

  @override
  List<Object?> get props => [id, username, displayName, activeFrame, activeNameStyle];
}
