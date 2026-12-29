import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'config_provider.dart';
import '../plugin_screen.dart';
import 'calibration_screen.dart';
import 'shadow_system_screen.dart';
import '../history/history_page.dart';
import '../sync/cloud_sync_page.dart';
import 'auto_change_settings_page.dart';
import 'widgets/settings_widgets.dart';
import 'dialogs/clear_storage_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("设置"),
      ),
      body: const SettingsContent(),
    );
  }
}

class SettingsContent extends ConsumerWidget {
  const SettingsContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = config.accentColor;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionTitle("身份锚点 (Identity)", accentColor),
        buildInfoCard(
            context,
            "Shadow ID: ${config.shadowId ?? 'Generating...'}",
            Icons.fingerprint),

        const SizedBox(height: 12),
        // Cloud Sync Tile
        ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          leading: Icon(Icons.cloud_sync, color: accentColor),
          title: Text("Cloud Sync",
              style: TextStyle(
                  color: colorScheme.onSurface, fontWeight: FontWeight.bold)),
          subtitle: Text("Backup & Restore Collections",
              style:
                  TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12)),
          trailing: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CloudSyncPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.black, // Contrast for accent color
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text("Manage"),
          ),
        ),

        const SizedBox(height: 24),
        SectionTitle("数字画像 (Profiling)", accentColor),

        // 性别/视觉偏好
        ThemeDropdownTile(
          label: "视觉偏好",
          value: config.gender,
          items: const {"male": "硬朗/机械", "female": "柔和/治愈", "other": "中性/自然"},
          onChanged: (val) => notifier.setGender(val!),
          accentColor: accentColor,
        ),

        // 年龄滑块
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text("  审美年龄段: ${config.age}岁",
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 12)),
        ),
        Slider(
          value: config.age.toDouble(),
          min: 10,
          max: 60,
          divisions: 10,
          label: '${config.age}岁',
          onChanged: (val) => notifier.setAge(val.toInt()),
        ),

        const SizedBox(height: 24),
        SectionTitle("算法权限 (Permissions)", accentColor),

        ThemeSwitchTile(
          title: "生理补偿 (Therapy)",
          subtitle: "高湿/低压天气自动推送视觉降温内容",
          value: config.enableTherapy,
          onChanged: (v) => notifier.toggleTherapyMode(v),
          accentColor: accentColor,
        ),
        ThemeSwitchTile(
          title: "低电量生态 (Eco)",
          subtitle: "电量<20%且未充电时强制OLED黑",
          value: config.enableEcoMode,
          onChanged: (v) => notifier.toggleEcoMode(v),
          accentColor: accentColor,
        ),
        ThemeSwitchTile(
          title: "环境感知 (Resonance)",
          subtitle: "允许读取Open-Meteo公开气象数据",
          value: config.enableWeather,
          onChanged: (v) => notifier.toggleWeatherAccess(v),
          accentColor: accentColor,
        ),
        ThemeSwitchTile(
          title: "勿扰模式 (DND)",
          subtitle: "睡眠时段降低刷新频率",
          value: config.enableDND,
          onChanged: (v) => notifier.toggleDND(v),
          accentColor: accentColor,
        ),

        const SizedBox(height: 24),
        SectionTitle("外观 (Appearance)", accentColor),

        ThemeDropdownTile(
          label: "Layout Strategy",
          value: config.layoutMode,
          items: const {"immersive": "Immersive", "waterfall": "Waterfall"},
          onChanged: (val) => notifier.setLayoutMode(val!),
          accentColor: accentColor,
        ),

        const SizedBox(height: 12),

        ThemeDropdownTile(
          label: "主题模式",
          value: config.themeMode,
          items: const {"light": "浅色", "dark": "深色", "system": "跟随系统"},
          onChanged: (val) => notifier.setThemeMode(val!),
          accentColor: accentColor,
        ),

        const SizedBox(height: 12),

        ThemeDropdownTile(
          label: "主题色调",
          value: config.themeColor,
          items: const {"warm": "暖色 (Amber)", "cool": "冷色 (Cyan)"},
          onChanged: (val) => notifier.setThemeColor(val!),
          accentColor: accentColor,
        ),

        const SizedBox(height: 24),
        SectionTitle("性能优化 (Performance)", accentColor),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("  图片预加载: ${config.preloadCount}张",
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 12)),
              if (config.preloadCount == 0)
                Text("关闭",
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Slider(
          value: config.preloadCount.toDouble(),
          min: 0,
          max: 10,
          divisions: 10,
          label: '${config.preloadCount}张',
          onChanged: (val) => notifier.setPreloadCount(val.toInt()),
        ),

        const SizedBox(height: 24),
        SectionTitle("内容管理 (Content)", accentColor),
        ListTile(
          leading: Icon(Icons.collections_bookmark, color: accentColor),
          title: Text("Collection Library",
              style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("Manage your favorites",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios,
              size: 14, color: colorScheme.onSurfaceVariant),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const HistoryPage(initialIndex: 1)),
            );
          },
        ),
        ListTile(
          leading: Icon(Icons.cached, color: accentColor),
          title: Text("Image Cache",
              style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("Clear memory cache",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: OutlinedButton(
            onPressed: () {
              PaintingBinding.instance.imageCache.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Memory Cache Cleared")));
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: accentColor,
              side: BorderSide(color: accentColor),
            ),
            child: const Text("Clear"),
          ),
        ),
        ListTile(
          leading: Icon(Icons.cleaning_services, color: accentColor),
          title: Text("Feed Storage",
              style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("Clear temporary feed data",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: colorScheme.onSurfaceVariant),
            onSelected: (val) async {
              final repo = ref.read(feedCacheRepositoryProvider);
              if (val == 'all') {
                await repo.clearAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("All cache cleared")));
                }
              } else if (val == 'custom') {
                showDialog(
                  context: context,
                  builder: (context) => const ClearStorageDialog(),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                  value: 'custom', child: Text("高级清理 (Advanced)")),
              const PopupMenuItem(
                  value: 'all', child: Text("全部清除 (Clear All)")),
            ],
          ),
        ),

        const SizedBox(height: 24),
        SectionTitle("系统配置 (System)", accentColor),

        ListTile(
          leading: const Icon(Icons.wallpaper, color: Colors.blueAccent),
          title: Text("自动更换壁纸", style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("配置自动更换策略和源",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios,
              size: 14, color: colorScheme.onSurfaceVariant),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AutoChangeSettingsPage()),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.tune, color: Colors.purpleAccent),
          title: Text("校准设置", style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("壁纸对齐、刷新间隔等",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios,
              size: 14, color: colorScheme.onSurfaceVariant),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CalibrationScreen()),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.security, color: Colors.green),
          title: Text("影子系统", style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("安全环境配置",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios,
              size: 14, color: colorScheme.onSurfaceVariant),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const ShadowSystemScreen()),
            );
          },
        ),

        const SizedBox(height: 24),
        SectionTitle("插件矩阵 (Plugins)", accentColor),

        ListTile(
          leading: const Icon(Icons.extension, color: Colors.orangeAccent),
          title: Text("管理源与策略", style: TextStyle(color: colorScheme.onSurface)),
          subtitle: Text("添加/管理插件",
              style: TextStyle(color: colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios,
              size: 14, color: colorScheme.onSurfaceVariant),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PluginScreen()),
            );
          },
        ),

        const SizedBox(height: 40),
        Center(
          child: Text("AURA v1.0.0",
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 10)),
        ),
      ],
    );
  }
}
