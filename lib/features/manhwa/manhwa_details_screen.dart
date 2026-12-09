import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final repo = context.read<ManhwaRepository>();
    final state = context.watch<AppStateController>();
    final work = repo.getById(widget.workId)!;
    final rawChapters = repo.getChaptersForWork(work.id);
    final chapters = _descending ? rawChapters : rawChapters.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(work.title),
        actions: [
          IconButton(
            tooltip: 'إضافة إلى قائمة',
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () {
              state.addWorkToList('list_fav', work.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تمت الإضافة إلى قائمة المفضلة')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [work.accentColor.withValues(alpha: 0.7), c.surface],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  work.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  '${work.author} • ${work.type} • ${work.status} • ★ ${work.rating}',
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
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
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final first = rawChapters.last;
                      context.push('/reader/${work.id}/${first.id}');
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('ابدأ القراءة'),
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
                subtitle: Text('${ch.pagesCount} صفحة'),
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
  }
}
