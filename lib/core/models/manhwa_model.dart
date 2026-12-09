import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ManhwaModel extends Equatable {
  final String id;
  final String title;
  final String synopsis;
  final String coverUrl;
  final String url;
  final String sourceId;
  final String sourceName;
  final String status; // 'مستمر' | 'مكتمل'
  final String type; // 'مانهوا' | 'مانجا' | 'ويب تون'
  final double rating;
  final int chaptersCount;
  final List<String> genres;
  final String author;
  final bool isTrending;
  final Color accentColor;

  const ManhwaModel({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.coverUrl,
    this.url = '',
    this.sourceId = 'azora',
    this.sourceName = 'Azora',
    required this.status,
    required this.type,
    required this.rating,
    required this.chaptersCount,
    required this.genres,
    required this.author,
    this.isTrending = false,
    this.accentColor = const Color(0xFF7C5CFF),
  });

  ManhwaModel copyWith({
    String? synopsis,
    String? coverUrl,
    String? status,
    int? chaptersCount,
    List<String>? genres,
    String? author,
  }) {
    return ManhwaModel(
      id: id,
      title: title,
      synopsis: synopsis ?? this.synopsis,
      coverUrl: coverUrl ?? this.coverUrl,
      url: url,
      sourceId: sourceId,
      sourceName: sourceName,
      status: status ?? this.status,
      type: type,
      rating: rating,
      chaptersCount: chaptersCount ?? this.chaptersCount,
      genres: genres ?? this.genres,
      author: author ?? this.author,
      isTrending: isTrending,
      accentColor: accentColor,
    );
  }

  @override
  List<Object?> get props => [id, title, url, sourceId, chaptersCount];
}
