import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/models/manhwa_model.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/scrapers/manga_source.dart';
import '../../core/services/app_state_controller.dart';
import '../../core/widgets/work_card.dart';
import '../../theme/app_colors.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();
    final sources = state.sources;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تصفّح المصادر', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'بحث شامل في المصادر',
            icon: const Icon(Icons.travel_explore_rounded),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: sources.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final src = sources[i];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: src.accentColor.withValues(alpha: 0.2),
                child: Text(
                  src.name.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: src.accentColor,
                    fontSize: 18,
                  ),
                ),
              ),
              title: Text(src.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${src.language} • ${src.baseUrl}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => _openSourceFeed(context, src),
                    child: const Text('الأحدث'),
                  ),
                  IconButton(
                    tooltip: 'تعديل رابط المصدر',
                    icon: Icon(Icons.edit_outlined, size: 20, color: c.textSecondary),
                    onPressed: () => _editDomainDialog(context, state, src),
                  ),
                  IconButton(
                    tooltip: src.isPinned ? 'مثبّت' : 'تثبيت',
                    icon: Icon(
                      src.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                      size: 20,
                      color: src.isPinned ? c.primary : c.textSecondary,
                    ),
                    onPressed: () => state.togglePinSource(src.id),
                  ),
                ],
              ),
              onTap: () => _openSourceFeed(context, src),
            ),
          );
        },
      ),
    );
  }

  void _openSourceFeed(BuildContext context, MangaSourceInfo source) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SourceFeedScreen(source: source)),
    );
  }

  Future<void> _editDomainDialog(
    BuildContext context,
    AppStateController state,
    MangaSourceInfo source,
  ) async {
    final ctrl = TextEditingController(text: source.baseUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تعديل رابط ${source.name}'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'الرابط الأساسي (Base URL)',
            hintText: 'https://example.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              state.updateSourceBaseUrl(source.id, ctrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class SourceFeedScreen extends StatefulWidget {
  final MangaSourceInfo source;

  const SourceFeedScreen({super.key, required this.source});

  @override
  State<SourceFeedScreen> createState() => _SourceFeedScreenState();
}

class _SourceFeedScreenState extends State<SourceFeedScreen> {
  late Future<List<ManhwaModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<ManhwaRepository>().scrapeSourceLatest(widget.source);
  }

  void _reload() {
    setState(() {
      _future = context.read<ManhwaRepository>().scrapeSourceLatest(widget.source);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.source.name} • الأحدث'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<ManhwaModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded, size: 48, color: c.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'تعذر جلب أعمال جديدة من ${widget.source.name} حالياً.\nيمكنك تعديل رابط الموقع أو المحاولة لاحقاً.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => WorkCard(
              work: items[i],
              onTap: () => context.push('/work/${items[i].id}'),
            ),
          );
        },
      ),
    );
  }
}
