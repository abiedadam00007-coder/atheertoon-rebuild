import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/companion/wameed_companion_widget.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/services/app_state_controller.dart';
import '../../core/widgets/work_card.dart';
import '../../theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final repo = context.read<ManhwaRepository>();
    final state = context.watch<AppStateController>();
    final allWorks = repo.getAllWorks();
    final trending = repo.getTrendingWorks();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: c.primary, size: 22),
            const SizedBox(width: 8),
            const Text(
              'أثير تون',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'التنزيلات',
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () => context.push('/offline'),
          ),
          IconButton(
            tooltip: 'البحث',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Wameed Companion Dock
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                WameedCompanionWidget(
                  mood: state.companionMood,
                  bond: state.companionBond,
                  size: 58,
                  onTap: () {
                    state.interactWithCompanion();
                    context.push('/companion');
                  },
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً ${state.user.displayName}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'وميض ${state.companionMood} • سلسلة ${state.companionStreak} أيام • الترابط ${state.companionBond}%',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.sports_esports_rounded, color: c.secondary),
                  tooltip: 'ألعاب وميض',
                  onPressed: () => context.push('/companion/arcade'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Hero Slider Preview
          SizedBox(
            height: 178,
            child: PageView.builder(
              itemCount: trending.length,
              controller: PageController(viewportFraction: 0.94),
              itemBuilder: (context, index) {
                final work = trending[index];
                return GestureDetector(
                  onTap: () => context.push('/work/${work.id}'),
                  child: Container(
                    margin: const EdgeInsets.only(left: 10),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          work.accentColor,
                          c.surfaceElevated,
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'الأكثر رواجاً • ${work.type}',
                            style: const TextStyle(fontSize: 11, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          work.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          work.synopsis,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Trending Horizontal Strip
          _SectionTitle(
            title: 'الأعمال الرائجة',
            actionLabel: 'قوائمي',
            onAction: () => context.push('/lists'),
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

          // All Works
          _SectionTitle(
            title: 'أحدث التحديثات',
            actionLabel: 'الكل',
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
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
