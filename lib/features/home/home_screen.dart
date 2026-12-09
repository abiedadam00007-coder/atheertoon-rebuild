import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/services/app_state_controller.dart';
import '../../core/widgets/work_card.dart';
import '../../theme/app_colors.dart';
import '../sources/sources_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSyncing = false;

  Future<void> _syncAllPinnedSources() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    final repo = context.read<ManhwaRepository>();
    final sources = context.read<AppStateController>().sources.where((s) => s.isPinned);

    await Future.wait(sources.take(4).map(repo.scrapeSourceLatest));
    if (mounted) {
      setState(() => _isSyncing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الأعمال تلقائياً من المصادر المثبتة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final repo = context.read<ManhwaRepository>();
    final state = context.watch<AppStateController>();
    final allWorks = repo.getAllWorks();
    final trending = repo.getTrendingWorks();
    final pinnedSources = state.sources.where((s) => s.isPinned).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.auto_stories_rounded, color: c.primary, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              AppConfig.appNameAr,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'جلب تلقائي من المصادر',
            icon: _isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
            onPressed: _syncAllPinnedSources,
          ),
          IconButton(
            tooltip: 'التنزيلات بدون إنترنت',
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () => context.push('/offline'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Banner: Free, Ad-free, No-Account, Auto-Scraping
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, color: c.secondary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppConfig.appName} • كل المميزات مجاناً',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'جلب تلقائي من 8 مصادر عربية • بدون إعلانات أو تسجيل دخول',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Pinned Sources Quick Bar
          _SectionTitle(
            title: 'المصادر المثبتة',
            actionLabel: 'كل المصادر',
            onAction: () => context.go('/sources'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pinnedSources.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final src = pinnedSources[i];
                return ActionChip(
                  avatar: CircleAvatar(
                    backgroundColor: src.accentColor,
                    child: Text(
                      src.name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ),
                  label: Text(src.name),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SourceFeedScreen(source: src)),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          // Trending Horizontal Strip
          _SectionTitle(
            title: 'الأعمال الرائجة',
            actionLabel: 'المكتبة',
            onAction: () => context.go('/lists'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 238,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: trending.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => WorkCard(
                work: trending[i],
                onTap: () => context.push('/work/${trending[i].id}'),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Latest Scraped / Catalog Works
          _SectionTitle(
            title: 'أحدث المانهوا والمانجا',
            actionLabel: 'بحث',
            onAction: () => context.go('/search'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 238,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: allWorks.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => WorkCard(
                work: allWorks[i],
                onTap: () => context.push('/work/${allWorks[i].id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionTitle({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
