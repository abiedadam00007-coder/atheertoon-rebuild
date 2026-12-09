import 'package:equatable/equatable.dart';

class ChapterModel extends Equatable {
  final String id;
  final String workId;
  final double number;
  final String title;
  final String url;
  final DateTime publishedAt;
  final int pagesCount;
  final List<String> imageUrls;
  final bool isRead;
  final bool isDownloaded;

  const ChapterModel({
    required this.id,
    required this.workId,
    required this.number,
    required this.title,
    this.url = '',
    required this.publishedAt,
    required this.pagesCount,
    this.imageUrls = const [],
    this.isRead = false,
    this.isDownloaded = false,
  });

  String get displayLabel {
    final numStr = number == number.truncateToDouble()
        ? number.toInt().toString()
        : number.toString();
    return title.isEmpty ? 'الفصل $numStr' : 'الفصل $numStr: $title';
  }

  ChapterModel copyWith({
    bool? isRead,
    bool? isDownloaded,
    List<String>? imageUrls,
    int? pagesCount,
  }) {
    return ChapterModel(
      id: id,
      workId: workId,
      number: number,
      title: title,
      url: url,
      publishedAt: publishedAt,
      pagesCount: pagesCount ?? this.pagesCount,
      imageUrls: imageUrls ?? this.imageUrls,
      isRead: isRead ?? this.isRead,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }

  @override
  List<Object?> get props => [id, workId, number, url, isRead, isDownloaded];
}
