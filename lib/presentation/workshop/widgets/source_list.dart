import 'package:flutter/material.dart';
import '../../../domain/entities/plugin.dart';
import '../../../infrastructure/services/plugin/source_manager_service.dart';
import '../../plugin_config_screen.dart';
import '../../plugin_test_page.dart';

class SourceList extends StatelessWidget {
  final List<PluginEntity> sources;
  final SourceManagerService manager;
  final Color accentColor;
  final VoidCallback onStateChanged;

  const SourceList({
    super.key,
    required this.sources,
    required this.manager,
    required this.accentColor,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sources.length,
      onReorder: (oldIndex, newIndex) async {
        await manager.reorderPlugins(oldIndex, newIndex);
        onStateChanged();
      },
      itemBuilder: (context, index) {
        final source = sources[index];
        return ListTile(
          key: ValueKey(source.identifier),
          tileColor:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.03),
          leading: _buildIcon(context, source.icon),
          title: Text(source.name,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          subtitle: Text(
            source.identifier,
            style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.3),
                fontSize: 11),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PluginConfigScreen(plugin: source),
              ),
            );
          },
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.science_outlined),
                tooltip: 'Test Source',
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.54),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PluginTestPage(plugin: source),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.settings,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.54),
                    size: 20),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PluginConfigScreen(plugin: source),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.redAccent, size: 20),
                onPressed: () => _showDeleteConfirmation(context, source),
              ),
              Switch(
                value: source.isEnabled,
                activeThumbColor: accentColor,
                onChanged: (val) async {
                  await manager.toggleSource(source.identifier, val);
                  onStateChanged();
                },
              ),
              Icon(Icons.drag_handle,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.38)),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, PluginEntity plugin) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("删除插件?", style: TextStyle(color: Colors.white)),
        content: Text(
          "确定要删除 '${plugin.name}' 吗？此操作无法撤销。",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: const Text("取消"),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text("删除", style: TextStyle(color: Colors.redAccent)),
            onPressed: () async {
              Navigator.pop(ctx);
              await manager.deleteSource(plugin.identifier);
              onStateChanged();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("已删除 ${plugin.name}")),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(BuildContext context, String? iconUrl) {
    if (iconUrl != null && iconUrl.isNotEmpty) {
      if (iconUrl.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            iconUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(Icons.image,
                color: Theme.of(context).colorScheme.onSurface),
          ),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            iconUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(Icons.image,
                color: Theme.of(context).colorScheme.onSurface),
          ),
        );
      }
    }
    return Icon(Icons.image, color: Theme.of(context).colorScheme.onSurface);
  }
}
