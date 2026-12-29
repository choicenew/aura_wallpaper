import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/infrastructure/services/plugin_installer.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import '../../domain/entities/plugin.dart';
import '../plugin_config_screen.dart'; // Keep for Install from Local if needed logic stays here, but InstallOptions extracted?
import 'package:aura_wallpaper/infrastructure/services/plugin/source_manager_service.dart';
import 'package:aura_wallpaper/infrastructure/strategy/services/strategy_service.dart';
import '../settings/settings_screen.dart';
import '../settings/config_provider.dart';
import 'widgets/strategy_section.dart'; // [NEW]
import 'widgets/source_list.dart'; // [NEW]

final pluginInstallerProvider = Provider<PluginInstaller>((ref) {
  return PluginInstaller(ref.read(pluginManagerProvider));
});

class WorkshopPage extends ConsumerStatefulWidget {
  const WorkshopPage({super.key});

  @override
  ConsumerState<WorkshopPage> createState() => _WorkshopPageState();
}

class _WorkshopPageState extends ConsumerState<WorkshopPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final accentColor = config.accentColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text("插件矩阵"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          labelColor: accentColor,
          tabs: const [
            Tab(text: "Store", icon: Icon(Icons.store)),
            Tab(text: "Settings", icon: Icon(Icons.settings)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStoreTab(accentColor),
          _buildSettingsTab(accentColor),
        ],
      ),
    );
  }

  Widget _buildStoreTab(Color accentColor) {
    final strategyService = ref.watch(strategyServiceProvider);
    final sourceManager = ref.watch(sourceManagerServiceProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Plugin Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => _showInstallOptions(context),
              icon: const Icon(Icons.add),
              label: const Text("安装新插�?),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),

          _buildSectionTitle("策略引擎 (Strategy)", accentColor),
          FutureBuilder<List<PluginEntity>>(
            future: strategyService.getAllStrategies(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                    child: CircularProgressIndicator(color: accentColor));
              }
              final strategies = snapshot.data!;
              return strategies.isEmpty
                  ? _buildEmptyState("暂无策略引擎")
                  : StrategySection(
                      strategies: strategies,
                      service: strategyService,
                      accentColor: accentColor,
                      onStateChanged: () => setState(() {}),
                    );
            },
          ),
          const SizedBox(height: 24),
          _buildSectionTitle("壁纸�?(Source)", accentColor),
          FutureBuilder<List<PluginEntity>>(
            future: sourceManager.getSources(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                    child: CircularProgressIndicator(color: accentColor));
              }
              final sources = snapshot.data!;
              return sources.isEmpty
                  ? _buildEmptyState("暂无壁纸�?)
                  : SourceList(
                      sources: sources,
                      manager: sourceManager,
                      accentColor: accentColor,
                      onStateChanged: () => setState(() {}),
                    );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab(Color accentColor) {
    return const SettingsContent();
  }

  Widget _buildSectionTitle(String title, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          color: accentColor,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(Icons.extension_off,
                size: 48,
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
            const SizedBox(height: 12),
            Text(message,
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.54))),
          ],
        ),
      ),
    );
  }

  void _showInstallOptions(BuildContext context) {
    final config = ref.watch(configProvider);
    final accentColor = config.accentColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "安装新引�?,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildOptionItem(
                icon: Icons.link,
                text: "�?GitHub / URL 安装",
                subtext: "支持粘贴 GitHub 仓库链接",
                onTap: () {
                  Navigator.pop(ctx);
                  _showUrlInputDialog(context, accentColor);
                },
                accentColor: accentColor,
              ),
              const Divider(color: Colors.white12),
              _buildOptionItem(
                icon: Icons.folder_zip,
                text: "从本地文件导�?,
                subtext: "支持 .zip �?.ht 脚本",
                onTap: () async {
                  Navigator.pop(ctx);
                  await _installFromLocal();
                },
                accentColor: accentColor,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String text,
    required String subtext,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: accentColor),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                Text(subtext,
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showUrlInputDialog(BuildContext context, Color accentColor) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("输入链接", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "https://github.com/user/repo",
            hintStyle: const TextStyle(color: Colors.white30),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: accentColor),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("取消"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.black,
            ),
            child: const Text("下载并安�?),
            onPressed: () async {
              Navigator.pop(ctx);
              await _installFromUrl(controller.text);
            },
          )
        ],
      ),
    );
  }

  Future<void> _installFromUrl(String url) async {
    try {
      final installer = ref.read(pluginInstallerProvider);
      await installer.installFromUrl(url);
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("�?安装成功")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("�?安装失败: $e")),
        );
      }
    }
  }

  Future<void> _installFromLocal() async {
    try {
      final installer = ref.read(pluginInstallerProvider);
      await installer.installFromLocalPicker();
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("�?安装成功")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("�?安装失败: $e")),
        );
      }
    }
  }
}
