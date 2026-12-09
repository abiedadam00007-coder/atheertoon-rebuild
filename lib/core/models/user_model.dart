import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String displayName;
  final String bio;
  final int readingMinutes;
  final int chaptersRead;
  final String activeFrame;
  final String activeNameStyle;

  const UserModel({
    required this.id,
    required this.displayName,
    required this.bio,
    this.readingMinutes = 0,
    this.chaptersRead = 0,
    this.activeFrame = 'الإطار الحر',
    this.activeNameStyle = 'Cairo Bold',
  });

  static const localReader = UserModel(
    id: 'local_reader',
    displayName: 'قارئ مانهوا زون',
    bio: 'قراءة حرة بدون إعلانات أو حساب • جميع المميزات مفتوحة',
    readingMinutes: 0,
    chaptersRead: 0,
  );

  UserModel copyWith({
    String? displayName,
    String? bio,
    String? activeFrame,
    String? activeNameStyle,
  }) {
    return UserModel(
      id: id,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      readingMinutes: readingMinutes,
      chaptersRead: chaptersRead,
      activeFrame: activeFrame ?? this.activeFrame,
      activeNameStyle: activeNameStyle ?? this.activeNameStyle,
    );
  }

  @override
  List<Object?> get props => [id, displayName, activeFrame, activeNameStyle];
}
