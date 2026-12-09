import 'package:dio/dio.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import '../models/chapter_model.dart';
import '../models/manhwa_model.dart';
import 'manga_source.dart';

class WebScraperService {
  final Dio _dio;

  WebScraperService()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 18),
            followRedirects: true,
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
              'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
              'Accept-Language': 'ar,en-US;q=0.9,en;q=0.8',
            },
          ),
        );

  Future<List<ManhwaModel>> fetchLatest(MangaSourceInfo source) async {
    final url = '${source.baseUrl}${source.latestPath}';
    final doc = await _fetchDocument(url, referer: source.baseUrl);
    if (doc == null) return const [];
    return _parseWorkCards(doc, source);
  }

  Future<List<ManhwaModel>> search(MangaSourceInfo source, String query) async {
    final encoded = Uri.encodeQueryComponent(query.trim());
    final path = source.searchPath.replaceAll('{query}', encoded);
    final url = '${source.baseUrl}$path';
    final doc = await _fetchDocument(url, referer: source.baseUrl);
    if (doc == null) return const [];
    return _parseWorkCards(doc, source);
  }

  Future<({ManhwaModel work, List<ChapterModel> chapters})> fetchDetails(
    ManhwaModel work,
  ) async {
    if (work.url.isEmpty) {
      return (work: work, chapters: const <ChapterModel>[]);
    }
    final doc = await _fetchDocument(work.url, referer: work.url);
    if (doc == null) {
      return (work: work, chapters: const <ChapterModel>[]);
    }

    // Extract synopsis
    final summaryEl = doc.querySelector(
      '.summary__content p, .description-summary p, .entry-content p, .story-info-right p',
    );
    final synopsis = summaryEl?.text.trim();

    // Extract genres
    final genreEls = doc.querySelectorAll('.genres-content a, .mgen a, .seriestugenre a');
    final genres = genreEls
        .map((e) => e.text.trim())
        .where((g) => g.isNotEmpty)
        .toList();

    // Extract chapters (Madara + MangaStream/Themesia + TeamX)
    final chapterEls = doc.querySelectorAll(
      'li.wp-manga-chapter a, #chapterlist li a, .eplister li a, .chapters-list a, a[href*="chapter"]',
    );

    final seenUrls = <String>{};
    final chapters = <ChapterModel>[];
    for (var i = 0; i < chapterEls.length; i++) {
      final el = chapterEls[i];
      final href = _normalizeUrl(el.attributes['href'] ?? '', work.url);
      final title = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (href.isEmpty || title.isEmpty || !seenUrls.add(href)) continue;

      final numMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(title);
      final number = numMatch != null
          ? double.tryParse(numMatch.group(1)!) ?? (chapterEls.length - i).toDouble()
          : (chapterEls.length - i).toDouble();

      chapters.add(
        ChapterModel(
          id: '${work.id}_ch_${chapters.length + 1}',
          workId: work.id,
          number: number,
          title: title,
          url: href,
          publishedAt: DateTime.now().subtract(Duration(days: i)),
          pagesCount: 0,
        ),
      );
    }

    final updatedWork = work.copyWith(
      synopsis: (synopsis != null && synopsis.isNotEmpty) ? synopsis : null,
      genres: genres.isNotEmpty ? genres : null,
      chaptersCount: chapters.isNotEmpty ? chapters.length : null,
    );

    return (work: updatedWork, chapters: chapters);
  }

  Future<List<String>> fetchChapterPages(String chapterUrl) async {
    if (chapterUrl.isEmpty) return const [];
    final doc = await _fetchDocument(chapterUrl, referer: chapterUrl);
    if (doc == null) return const [];

    final imgEls = doc.querySelectorAll(
      'div.reading-content img, .page-break img, #readerarea img, .chapter-content img, .rdminimal img',
    );

    final urls = <String>[];
    for (final img in imgEls) {
      final raw = img.attributes['data-src'] ??
          img.attributes['data-lazy-src'] ??
          img.attributes['src'] ??
          '';
      final cleaned = _normalizeUrl(raw.trim(), chapterUrl);
      if (cleaned.startsWith('http') && !cleaned.contains('logo')) {
        urls.add(cleaned);
      }
    }
    return urls;
  }

  Future<dom.Document?> _fetchDocument(String url, {required String referer}) async {
    try {
      final res = await _dio.get<String>(
        url,
        options: Options(headers: {'Referer': referer}),
      );
      final body = res.data;
      if (body == null || body.isEmpty) return null;
      return html_parser.parse(body);
    } catch (_) {
      return null;
    }
  }

  List<ManhwaModel> _parseWorkCards(dom.Document doc, MangaSourceInfo source) {
    final cards = doc.querySelectorAll(
      'div.page-item-detail, div.c-tabs-item__content, div.bsx, div.uta, article.manga, div.listupd .bs',
    );

    final items = <ManhwaModel>[];
    final seen = <String>{};

    for (final card in cards) {
      final linkEl = card.querySelector(
        '.post-title a, .tt a, h3 a, h4 a, a[title], a',
      );
      final href = _normalizeUrl(linkEl?.attributes['href'] ?? '', source.baseUrl);
      final title = (linkEl?.attributes['title'] ?? linkEl?.text ?? '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (title.isEmpty || href.isEmpty || !seen.add(href)) continue;

      final imgEl = card.querySelector('img');
      final rawImg = imgEl?.attributes['data-src'] ??
          imgEl?.attributes['data-lazy-src'] ??
          imgEl?.attributes['src'] ??
          '';
      final coverUrl = _normalizeUrl(rawImg.trim(), source.baseUrl);

      items.add(
        ManhwaModel(
          id: '${source.id}_${href.hashCode.abs()}',
          title: title,
          synopsis: 'عمل مجلوب تلقائياً من مصدر ${source.name}.',
          coverUrl: coverUrl,
          url: href,
          sourceId: source.id,
          sourceName: source.name,
          status: 'مستمر',
          type: 'مانهوا',
          rating: 4.8,
          chaptersCount: 0,
          genres: const ['أكشن', 'فانتازيا'],
          author: source.name,
          isTrending: items.length < 4,
          accentColor: source.accentColor,
        ),
      );
    }
    return items;
  }

  String _normalizeUrl(String raw, String base) {
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('//')) return 'https:$raw';
    try {
      return Uri.parse(base).resolve(raw).toString();
    } catch (_) {
      return raw;
    }
  }
}
