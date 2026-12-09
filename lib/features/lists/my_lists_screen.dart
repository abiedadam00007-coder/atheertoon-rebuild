import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/repositories/manhwa_repository.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class MyListsScreen extends StatelessWidget {
  const MyListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();
    final repo = context.read<ManhwaRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('قوائمي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              state.createUserList('قائمة جديدة', 'أعمال مختارة');
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.userLists.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final list = state.userLists[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        list.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${list.workIds.length} أعمال',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(list.description, style: TextStyle(fontSize: 12, color: c.textSecondary)),
                  if (list.workIds.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: list.workIds.map((id) {
                        final w = repo.getById(id);
                        return ActionChip(
                          label: Text(w?.title ?? id),
                          onPressed: () => context.push('/work/$id'),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
