import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class OfflineHubScreen extends StatelessWidget {
  const OfflineHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();
    final chapters = state.downloadedChapters;

    return Scaffold(
      appBar: AppBar(title: const Text('مركز القراءة بدون إنترنت')),
      body: chapters.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_rounded, size: 54, color: c.textSecondary),
                  const SizedBox(height: 12),
                  Text(
                    'لا توجد فصول محمّلة بعد',
                    style: TextStyle(fontSize: 15, color: c.textSecondary),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: chapters.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final ch = chapters[i];
                return Card(
                  child: ListTile(
                    title: Text(ch.displayLabel),
                    subtitle: Text('${ch.pagesCount} صفحة • محفوظ محلياً'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline, color: c.danger),
                      onPressed: () => state.toggleDownloadChapter(ch),
                    ),
                    onTap: () => context.push('/reader/${ch.workId}/${ch.id}'),
                  ),
                );
              },
            ),
    );
  }
}
