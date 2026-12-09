import 'package:equatable/equatable.dart';

class ChapterModel extends Equatable {
  final String id;
  final String workId;
  final double number;
  final String title;
  final DateTime publishedAt;
  final int pagesCount;
  final bool isLocked;
  final bool isRead;
  final bool isDownloaded;

  const ChapterModel({
    required this.id,
    required this.workId,
    required this.number,
    required this.title,
    required this.publishedAt,
    required this.pagesCount,
    this.isLocked = false,
    this.isRead = false,
    this.isDownloaded = false,
  });

  String get displayLabel {
    final numStr = number == number.truncateToDouble()
        ? number.toInt().toString()
        : number.toString();
    return title.isEmpty ? 'الفصل $numStr' : 'الفصل $numStr: $title';
  }

  ChapterModel copyWith({bool? isRead, bool? isDownloaded}) {
    return ChapterModel(
      id: id,
      workId: workId,
      number: number,
      title: title,
      publishedAt: publishedAt,
      pagesCount: pagesCount,
      isLocked: isLocked,
      isRead: isRead ?? this.isRead,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }

  @override
  List<Object?> get props => [id, workId, number, isRead, isDownloaded];
}
