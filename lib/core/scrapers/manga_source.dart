import 'package:flutter/material.dart';

class MangaSourceInfo {
  final String id;
  final String name;
  final String language;
  final String baseUrl;
  final String latestPath;
  final String searchPath;
  final Color accentColor;
  final bool isPinned;

  const MangaSourceInfo({
    required this.id,
    required this.name,
    this.language = 'العربية',
    required this.baseUrl,
    this.latestPath = '/manga/?m_orderby=latest',
    this.searchPath = '/?s={query}&post_type=wp-manga',
    required this.accentColor,
    this.isPinned = true,
  });

  MangaSourceInfo copyWith({String? baseUrl, bool? isPinned}) {
    return MangaSourceInfo(
      id: id,
      name: name,
      language: language,
      baseUrl: baseUrl ?? this.baseUrl,
      latestPath: latestPath,
      searchPath: searchPath,
      accentColor: accentColor,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}

class MangaSourcesCatalog {
  static const List<MangaSourceInfo> defaultSources = [
    MangaSourceInfo(
      id: 'azora',
      name: 'Azora',
      baseUrl: 'https://azoramoon.com',
      latestPath: '/series/?m_orderby=latest',
      accentColor: Color(0xFFF59E0B),
    ),
    MangaSourceInfo(
      id: 'lavascans',
      name: 'Lava Scans',
      baseUrl: 'https://lavatoons.com',
      latestPath: '/manga/',
      accentColor: Color(0xFF0EA5E9),
    ),
    MangaSourceInfo(
      id: 'mangaswat',
      name: 'MangaSwat',
      baseUrl: 'https://swatmanhua.com',
      latestPath: '/manga/',
      accentColor: Color(0xFFD97706),
    ),
    MangaSourceInfo(
      id: 'mangatek',
      name: 'MangaTek',
      baseUrl: 'https://mangatek.com',
      latestPath: '/manga/?m_orderby=latest',
      accentColor: Color(0xFF6366F1),
    ),
    MangaSourceInfo(
      id: 'murim',
      name: 'Murim',
      baseUrl: 'https://murimscans.com',
      latestPath: '/manga/?m_orderby=latest',
      accentColor: Color(0xFF64748B),
    ),
    MangaSourceInfo(
      id: 'teamx',
      name: 'Team X',
      baseUrl: 'https://olympustaff.com',
      latestPath: '/series/',
      searchPath: '/series/?search={query}',
      accentColor: Color(0xFFEF4444),
    ),
    MangaSourceInfo(
      id: 'areamanga',
      name: 'أريا مانجا',
      baseUrl: 'https://areamanga.com',
      latestPath: '/manga/?m_orderby=latest',
      accentColor: Color(0xFF3B82F6),
    ),
    MangaSourceInfo(
      id: 'mangalek',
      name: 'مانجا ليك',
      baseUrl: 'https://lekmanga.net',
      latestPath: '/manga/?m_orderby=latest',
      accentColor: Color(0xFF10B981),
    ),
  ];
}
