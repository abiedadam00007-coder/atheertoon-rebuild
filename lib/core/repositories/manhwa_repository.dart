import 'package:flutter/material.dart';
import '../models/chapter_model.dart';
import '../models/manhwa_model.dart';
import '../scrapers/manga_source.dart';
import '../scrapers/web_scraper_service.dart';

class ManhwaRepository {
  final WebScraperService _scraper;

  ManhwaRepository({WebScraperService? scraper})
      : _scraper = scraper ?? WebScraperService();

  final Map<String, ManhwaModel> _cache = {};
  final Map<String, List<ChapterModel>> _chaptersCache = {};

  static const List<ManhwaModel> _fallbackCatalog = [
    ManhwaModel(
      id: 'azora_demo_1',
      title: 'ظلال السيوف السماوية',
      synopsis: 'محارب شاب يستعيد قوة عشيرته المنسية في عالم الفنون القتالية.',
      coverUrl: '',
      sourceId: 'azora',
      sourceName: 'Azora',
      status: 'مستمر',
      type: 'مانهوا',
      rating: 4.9,
      chaptersCount: 142,
      genres: ['أكشن', 'فانتازيا', 'فنون قتالية'],
      author: 'Azora',
      isTrending: true,
      accentColor: Color(0xFFF59E0B),
    ),
    ManhwaModel(
      id: 'teamx_demo_2',
      title: 'حارس البوابة الزمنية',
      synopsis: 'مع انفتاح البوابات الغامضة، يكتشف طالب قدرته على قراءة مسارات الزمن.',
      coverUrl: '',
      sourceId: 'teamx',
      sourceName: 'Team X',
      status: 'مستمر',
      type: 'ويب تون',
      rating: 4.8,
      chaptersCount: 86,
      genres: ['خيال علمي', 'إثارة', 'غموض'],
      author: 'Team X',
      isTrending: true,
      accentColor: Color(0xFFEF4444),
    ),
    ManhwaModel(
      id: 'mangalek_demo_3',
      title: 'تاج الإمبراطورة الصامتة',
      synopsis: 'أميرة منفية تعود بخطة ذكية لاستعادة عرشها وسط مكائد القصر.',
      coverUrl: '',
      sourceId: 'mangalek',
      sourceName: 'مانجا ليك',
      status: 'مكتمل',
      type: 'مانهوا',
      rating: 4.7,
      chaptersCount: 110,
      genres: ['دراما', 'تاريخي', 'نفسي'],
      author: 'مانجا ليك',
      isTrending: false,
      accentColor: Color(0xFF10B981),
    ),
    ManhwaModel(
      id: 'murim_demo_4',
      title: 'سيد الموريم الأعلى',
      synopsis: 'عودة مقاتل أسطوري إلى شبابه لتغيير مصير طائفته.',
      coverUrl: '',
      sourceId: 'murim',
      sourceName: 'Murim',
      status: 'مستمر',
      type: 'مانهوا',
      rating: 4.9,
      chaptersCount: 204,
      genres: ['موريم', 'أكشن', 'مغامرة'],
      author: 'Murim',
      isTrending: true,
      accentColor: Color(0xFF64748B),
    ),
  ];

  List<ManhwaModel> getAllWorks() {
    if (_cache.isEmpty) {
      for (final item in _fallbackCatalog) {
        _cache[item.id] = item;
      }
    }
    return _cache.values.toList();
  }

  List<ManhwaModel> getTrendingWorks() =>
      getAllWorks().where((w) => w.isTrending).toList();

  ManhwaModel? getById(String id) => _cache[id] ?? _fallbackCatalog.first;

  Future<List<ManhwaModel>> scrapeSourceLatest(MangaSourceInfo source) async {
    final scraped = await _scraper.fetchLatest(source);
    if (scraped.isNotEmpty) {
      for (final item in scraped) {
        _cache[item.id] = item;
      }
      return scraped;
    }
    return getAllWorks().where((w) => w.sourceId == source.id).toList();
  }

  Future<List<ManhwaModel>> searchAcrossSources(
    String query, {
    required List<MangaSourceInfo> sources,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return getAllWorks();

    final results = <ManhwaModel>[];
    final futures = sources.take(4).map((s) => _scraper.search(s, q));
    final batches = await Future.wait(futures);
    for (final list in batches) {
      for (final item in list) {
        _cache[item.id] = item;
        results.add(item);
      }
    }

    if (results.isNotEmpty) return results;

    return getAllWorks()
        .where((w) =>
            w.title.toLowerCase().contains(q.toLowerCase()) ||
            w.sourceName.toLowerCase().contains(q.toLowerCase()))
        .toList();
  }

  Future<({ManhwaModel work, List<ChapterModel> chapters})> loadWorkDetails(
    String workId,
  ) async {
    final work = getById(workId)!;
    if (work.url.isNotEmpty) {
      final res = await _scraper.fetchDetails(work);
      _cache[work.id] = res.work;
      if (res.chapters.isNotEmpty) {
        _chaptersCache[work.id] = res.chapters;
        return res;
      }
    }
    return (work: work, chapters: getChaptersForWork(workId));
  }

  Future<List<String>> loadChapterImages(ChapterModel chapter) async {
    if (chapter.imageUrls.isNotEmpty) return chapter.imageUrls;
    if (chapter.url.isNotEmpty) {
      return _scraper.fetchChapterPages(chapter.url);
    }
    return const [];
  }

  List<ChapterModel> getChaptersForWork(String workId) {
    if (_chaptersCache.containsKey(workId)) return _chaptersCache[workId]!;
    final work = getById(workId);
    final total = (work?.chaptersCount ?? 15).clamp(5, 20);
    return List.generate(total, (index) {
      final num = total - index;
      return ChapterModel(
        id: '${workId}_ch_$num',
        workId: workId,
        number: num.toDouble(),
        title: num == total ? 'أحدث فصل' : '',
        publishedAt: DateTime.now().subtract(Duration(days: index * 2)),
        pagesCount: 10,
      );
    });
  }
}
