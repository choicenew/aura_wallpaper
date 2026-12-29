import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config_provider.dart';

class CalibrationScreen extends ConsumerWidget {
  const CalibrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Text('校准设置',
            style: TextStyle(
                color: Theme.of(context).textTheme.titleLarge?.color,
                fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle("壁纸显示", colorScheme),
          const SizedBox(height: 12),

          // 对齐方式
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("对齐方式", style: TextStyle(color: colorScheme.onSurface)),
                DropdownButton<String>(
                  value: config.wallpaperAlignment ?? 'center',
                  dropdownColor: colorScheme.surface,
                  underline: const SizedBox(),
                  icon: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
                  style: TextStyle(color: colorScheme.onSurface),
                  items: [
                    DropdownMenuItem(value: 'center', child: Text('居中')),
                    DropdownMenuItem(value: 'top', child: Text('顶部对齐')),
                    DropdownMenuItem(value: 'bottom', child: Text('底部对齐')),
                  ],
                  onChanged: (val) => notifier.setWallpaperAlignment(val!),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          _SectionTitle("刷新策略", colorScheme),
          const SizedBox(height: 12),

          // 刷新间隔
          Text("  刷新间隔: ${config.refreshIntervalMinutes}分钟",
              style:
                  TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12)),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colorScheme.primary,
              thumbColor: colorScheme.onSurface,
              inactiveTrackColor: colorScheme.onSurface.withOpacity(0.2),
            ),
            child: Slider(
              value: config.refreshIntervalMinutes.toDouble(),
              min: 15,
              max: 360,
              divisions: 23,
              label: '${config.refreshIntervalMinutes}分钟',
              onChanged: (val) => notifier.setRefreshInterval(val.toInt()),
            ),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Icon(Icons.info_outline,
                    color: colorScheme.onSurfaceVariant, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text("刷新间隔仅在非勿扰模式下生效。实际刷新还受算法调度影响。",
                      style: TextStyle(
                          color: colorScheme.onSurfaceVariant, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _SectionTitle(String text, ColorScheme colorScheme) {
    return Text(text,
        style: TextStyle(
            color: colorScheme.primary, fontSize: 12, letterSpacing: 1.2));
  }
}
