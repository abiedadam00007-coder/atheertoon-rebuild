import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ManhwaModel extends Equatable {
  final String id;
  final String title;
  final String synopsis;
  final String coverUrl;
  final String bannerUrl;
  final String status; // 'مستمر' | 'مكتمل'
  final String type; // 'مانهوا' | 'مانجا' | 'ويب تون'
  final double rating;
  final int views;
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
    required this.bannerUrl,
    required this.status,
    required this.type,
    required this.rating,
    required this.views,
    required this.chaptersCount,
    required this.genres,
    required this.author,
    this.isTrending = false,
    this.accentColor = const Color(0xFF7C5CFF),
  });

  factory ManhwaModel.fromJson(Map<String, dynamic> json) {
    return ManhwaModel(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      synopsis: json['synopsis'] ?? '',
      coverUrl: json['cover_url'] ?? '',
      bannerUrl: json['banner_url'] ?? '',
      status: json['status'] ?? 'مستمر',
      type: json['type'] ?? 'مانهوا',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      views: (json['views'] as num?)?.toInt() ?? 0,
      chaptersCount: (json['chapters_count'] as num?)?.toInt() ?? 0,
      genres: (json['genres'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      author: json['author'] ?? 'غير معروف',
      isTrending: json['is_trending'] ?? false,
      accentColor: const Color(0xFF7C5CFF),
    );
  }

  @override
  List<Object?> get props => [id, title, chaptersCount, rating];
}
