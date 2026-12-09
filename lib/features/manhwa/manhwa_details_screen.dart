import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/models/chapter_model.dart';
import '../../core/models/manhwa_model.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class ManhwaDetailsScreen extends StatefulWidget {
  final String workId;

  const ManhwaDetailsScreen({super.key, required this.workId});

  @override
  State<ManhwaDetailsScreen> createState() => _ManhwaDetailsScreenState();
}

class _ManhwaDetailsScreenState extends State<ManhwaDetailsScreen> {
  bool _descending = true;
  late Future<({ManhwaModel work, List<ChapterModel> chapters})> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<ManhwaRepository>().loadWorkDetails(widget.workId);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();

    return FutureBuilder<({ManhwaModel work, List<ChapterModel> chapters})>(
      future: _future,
      builder: (context, snapshot) {
        final work = snapshot.data?.work ??
            context.read<ManhwaRepository>().getById(widget.workId)!;
        final rawChapters = snapshot.data?.chapters ??
            context.read<ManhwaRepository>().getChaptersForWork(widget.workId);
        final chapters = _descending ? rawChapters : rawChapters.reversed.toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(work.title),
            actions: [
              IconButton(
                tooltip: 'حفظ في المفضلة',
                icon: const Icon(Icons.bookmark_add_outlined),
                onPressed: () {
                  state.addWorkToList('list_fav', work.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم الحفظ في المكتبة المفضلة')),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(),
                ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [work.accentColor.withValues(alpha: 0.65), c.surface],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (work.coverUrl.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: work.coverUrl,
                              width: 86,
                              height: 120,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                        if (work.coverUrl.isNotEmpty) const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                work.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'المصدر: ${work.sourceName} • ${work.type} • ${work.status}',
                                style: TextStyle(fontSize: 13, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(work.synopsis, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: work.genres
                          .map((g) => Chip(label: Text(g, style: const TextStyle(fontSize: 12))))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    if (rawChapters.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            final first = rawChapters.last;
                            context.push('/reader/${work.id}/${first.id}');
                          },
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('ابدأ القراءة مجاناً'),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الفصول (${chapters.length})',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _descending = !_descending),
                    icon: const Icon(Icons.swap_vert),
                    label: Text(_descending ? 'الأحدث أولاً' : 'الأقدم أولاً'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...chapters.map((ch) {
                final isRead = state.readChapterIds.contains(ch.id);
                final isDownloaded = state.isChapterDownloaded(ch.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      ch.displayLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isRead ? c.textSecondary : c.textPrimary,
                      ),
                    ),
                    subtitle: Text(ch.url.isNotEmpty ? 'جاهز للقراءة المباشرة' : '${ch.pagesCount} صفحة'),
                    trailing: IconButton(
                      icon: Icon(
                        isDownloaded ? Icons.download_done_rounded : Icons.download_outlined,
                        color: isDownloaded ? c.success : c.textSecondary,
                      ),
                      onPressed: () => state.toggleDownloadChapter(ch),
                    ),
                    onTap: () => context.push('/reader/${work.id}/${ch.id}'),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
