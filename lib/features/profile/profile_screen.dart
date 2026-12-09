import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();
    final user = state.user;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والمظهر')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: c.primary,
                    child: const Icon(Icons.auto_stories_rounded, size: 28, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.bio,
                          style: TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'تخصيص السمة (مجاني بالكامل)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ThemeChip(
                label: 'الداكن الافتراضي',
                preset: AppThemePresetId.defaultDark,
                current: state.themePreset,
                onTap: state.setThemePreset,
              ),
              _ThemeChip(
                label: 'AMOLED منتصف الليل',
                preset: AppThemePresetId.amoledMidnight,
                current: state.themePreset,
                onTap: state.setThemePreset,
              ),
              _ThemeChip(
                label: 'الليل القرمزي',
                preset: AppThemePresetId.crimsonNight,
                current: state.themePreset,
                onTap: state.setThemePreset,
              ),
              _ThemeChip(
                label: 'الزمرد العميق',
                preset: AppThemePresetId.emeraldAbyss,
                current: state.themePreset,
                onTap: state.setThemePreset,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('وضع توفير البيانات'),
                  subtitle: const Text('تقليل جودة التحميل المسبق للصور'),
                  value: state.dataSaverEnabled,
                  onChanged: state.toggleDataSaver,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('القراءة العمودية (Webtoon)'),
                  subtitle: const Text('تمرير عمودي مستمر بدل التقليب الأفقي'),
                  value: state.verticalReaderMode,
                  onChanged: (v) => state.setReaderMode(vertical: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '${AppConfig.appName} v${AppConfig.versionName} • ${AppConfig.packageName}',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final String label;
  final AppThemePresetId preset;
  final AppThemePresetId current;
  final ValueChanged<AppThemePresetId> onTap;

  const _ThemeChip({
    required this.label,
    required this.preset,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: preset == current,
      onSelected: (_) => onTap(preset),
    );
  }
}
