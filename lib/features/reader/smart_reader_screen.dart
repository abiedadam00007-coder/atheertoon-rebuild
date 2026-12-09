import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/chapter_model.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class SmartReaderScreen extends StatefulWidget {
  final String workId;
  final String chapterId;

  const SmartReaderScreen({
    super.key,
    required this.workId,
    required this.chapterId,
  });

  @override
  State<SmartReaderScreen> createState() => _SmartReaderScreenState();
}

class _SmartReaderScreenState extends State<SmartReaderScreen> {
  bool _showOverlay = true;
  late Future<List<String>> _pagesFuture;
  late ChapterModel _chapter;

  @override
  void initState() {
    super.initState();
    final repo = context.read<ManhwaRepository>();
    final chapters = repo.getChaptersForWork(widget.workId);
    _chapter = chapters.firstWhere(
      (ch) => ch.id == widget.chapterId,
      orElse: () => chapters.first,
    );
    _pagesFuture = repo.loadChapterImages(_chapter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppStateController>().markChapterRead(widget.chapterId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final repo = context.read<ManhwaRepository>();
    final state = context.watch<AppStateController>();
    final work = repo.getById(widget.workId)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FutureBuilder<List<String>>(
            future: _pagesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final imageUrls = snapshot.data ?? const [];
              final itemCount = imageUrls.isNotEmpty ? imageUrls.length : _chapter.pagesCount;

              return Opacity(
                opacity: state.readerBrightness,
                child: GestureDetector(
                  onTap: () => setState(() => _showOverlay = !_showOverlay),
                  child: state.verticalReaderMode
                      ? ListView.builder(
                          itemCount: itemCount,
                          itemBuilder: (context, i) => imageUrls.isNotEmpty
                              ? _NetworkPageImage(url: imageUrls[i], referer: _chapter.url)
                              : _DemoPageCard(
                                  pageNumber: i + 1,
                                  total: itemCount,
                                  accent: work.accentColor,
                                  chapterLabel: _chapter.displayLabel,
                                ),
                        )
                      : PageView.builder(
                          itemCount: itemCount,
                          itemBuilder: (context, i) => imageUrls.isNotEmpty
                              ? _NetworkPageImage(url: imageUrls[i], referer: _chapter.url)
                              : _DemoPageCard(
                                  pageNumber: i + 1,
                                  total: itemCount,
                                  accent: work.accentColor,
                                  chapterLabel: _chapter.displayLabel,
                                ),
                        ),
                ),
              );
            },
          ),
          if (_showOverlay) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AppBar(
                backgroundColor: Colors.black.withValues(alpha: 0.78),
                title: Text(
                  '${work.title} • ${_chapter.displayLabel}',
                  style: const TextStyle(fontSize: 15),
                ),
                actions: [
                  IconButton(
                    tooltip: state.verticalReaderMode ? 'الوضع الأفقي' : 'الوضع العمودي',
                    icon: Icon(
                      state.verticalReaderMode
                          ? Icons.view_carousel_outlined
                          : Icons.view_day_outlined,
                    ),
                    onPressed: () =>
                        state.setReaderMode(vertical: !state.verticalReaderMode),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black.withValues(alpha: 0.82),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.brightness_6_outlined, color: Colors.white, size: 20),
                    Expanded(
                      child: Slider(
                        value: state.readerBrightness,
                        min: 0.3,
                        max: 1.0,
                        activeColor: c.primary,
                        onChanged: state.setReaderBrightness,
                      ),
                    ),
                    Text(
                      state.verticalReaderMode ? 'عمودي' : 'أفقي',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NetworkPageImage extends StatelessWidget {
  final String url;
  final String referer;

  const _NetworkPageImage({required this.url, required this.referer});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      httpHeaders: referer.isNotEmpty ? {'Referer': referer} : null,
      fit: BoxFit.fitWidth,
      placeholder: (_, __) => const SizedBox(
        height: 360,
        child: Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (_, __, ___) => const SizedBox(
        height: 220,
        child: Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 42),
        ),
      ),
    );
  }
}

class _DemoPageCard extends StatelessWidget {
  final int pageNumber;
  final int total;
  final Color accent;
  final String chapterLabel;

  const _DemoPageCard({
    required this.pageNumber,
    required this.total,
    required this.accent,
    required this.chapterLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 460,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.28),
            const Color(0xFF141620),
          ],
        ),
        border: Border.all(color: Colors.white12),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, size: 52, color: Colors.white.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            Text(
              '$chapterLabel — صفحة $pageNumber من $total',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            const Text(
              'ManhwaZone • قراءة مجانية بدون إعلانات',
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
