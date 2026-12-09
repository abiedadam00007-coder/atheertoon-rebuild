import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  @override
  void initState() {
    super.initState();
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
    final chapters = repo.getChaptersForWork(work.id);
    final chapter = chapters.firstWhere(
      (ch) => ch.id == widget.chapterId,
      orElse: () => chapters.first,
    );

    final pages = List.generate(chapter.pagesCount, (i) => i + 1);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Opacity(
            opacity: state.readerBrightness,
            child: GestureDetector(
              onTap: () => setState(() => _showOverlay = !_showOverlay),
              child: state.verticalReaderMode
                  ? ListView.builder(
                      itemCount: pages.length,
                      itemBuilder: (context, i) => _ReaderPageCard(
                        pageNumber: pages[i],
                        total: pages.length,
                        accent: work.accentColor,
                        chapterLabel: chapter.displayLabel,
                      ),
                    )
                  : PageView.builder(
                      itemCount: pages.length,
                      itemBuilder: (context, i) => _ReaderPageCard(
                        pageNumber: pages[i],
                        total: pages.length,
                        accent: work.accentColor,
                        chapterLabel: chapter.displayLabel,
                      ),
                    ),
            ),
          ),
          if (_showOverlay) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AppBar(
                backgroundColor: Colors.black.withValues(alpha: 0.78),
                title: Text('${work.title} • ${chapter.displayLabel}',
                    style: const TextStyle(fontSize: 15)),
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

class _ReaderPageCard extends StatelessWidget {
  final int pageNumber;
  final int total;
  final Color accent;
  final String chapterLabel;

  const _ReaderPageCard({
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
              'القارئ الذكي • وضع المعاينة النظيف',
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
