import 'package:flutter/material.dart';
import '../../../domain/entities/plugin.dart';
import '../../../infrastructure/strategy/services/strategy_service.dart';
import '../../plugin_config_screen.dart';

class StrategySection extends StatelessWidget {
  final List<PluginEntity> strategies;
  final StrategyService service;
  final Color accentColor;
  final VoidCallback onStateChanged;

  const StrategySection({
    super.key,
    required this.strategies,
    required this.service,
    required this.accentColor,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160, // Increased height to accommodate Switch
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: strategies.length,
        itemBuilder: (context, index) {
          final strategy = strategies[index];
          return _buildStrategyCard(context, strategy);
        },
      ),
    );
  }

  Widget _buildStrategyCard(BuildContext context, PluginEntity strategy) {
    return Container(
      width: 140,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: strategy.isEnabled
            ? accentColor.withOpacity(0.1)
            : const Color.fromARGB(255, 0, 0, 0).withOpacity(0.05),
        border: Border.all(
          color: strategy.isEnabled
              ? accentColor
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              _buildIcon(context, strategy.icon, strategy.isEnabled),
              const SizedBox(height: 8),
              Text(
                strategy.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: strategy.isEnabled
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                  fontSize: 12,
                  fontWeight:
                      strategy.isEnabled ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
              // [NEW] Added Switch
              Transform.scale(
                scale: 0.7,
                child: Switch(
                  value: strategy.isEnabled,
                  activeColor: accentColor,
                  onChanged: (val) async {
                    if (val) {
                      await service.activateStrategy(strategy.identifier);
                    } else {
                      // Optional: Allow turning off? StrategyService.activateStrategy disables others.
                      // Use a method to disable this specific one if needed,
                      // but usually Strategies are radio-like.
                      // For now, let's assume strict radio for 'on',
                      // but we can disable if user explicitly clicks off?
                      // Actually, let's just re-trigger activation if it's a radio replacement,
                      // but if they want to turn it OFF, we should probably support that.
                      // For now, standard behavior: Click switch to ON -> Activate.
                      // Click to OFF -> Do nothing or Disable?
                      // Let's implement toggle functionality in the UI at least.
                      // Since we don't have 'deactivateStrategy' easily exposed without more logic,
                      // We will just let the 'activateStrategy' handle the ON case.
                      // If user turns OFF, maybe we shouldn't do anything or
                      // implement a 'disableAll' logic?
                      // Let's stick to 'activate' logic for now as it's safe.
                      // Or better: Re-click to toggle?
                    }
                    // Actually, simplified: Always activate on changed for now if it acts as Radio.
                    if (val) {
                      await service.activateStrategy(strategy.identifier);
                      onStateChanged();
                    }
                  },
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            top: 0,
            child: InkWell(
              onTap: () => _showDeleteStrategyConfirmation(context, strategy),
              child: Icon(
                Icons.delete_outline,
                size: 18,
                color: strategy.isEnabled
                    ? accentColor.withOpacity(0.7)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PluginConfigScreen(plugin: strategy),
                  ),
                );
              },
              child: Icon(
                Icons.settings,
                size: 18,
                color: strategy.isEnabled
                    ? accentColor
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteStrategyConfirmation(
      BuildContext context, PluginEntity strategy) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("删除策略?", style: TextStyle(color: Colors.white)),
        content: Text(
          "确定要删�?'${strategy.name}' 吗？此操作无法撤销�?,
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
              await service.deleteStrategy(strategy.identifier);
              onStateChanged();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("已删�?${strategy.name}")),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(BuildContext context, String? iconUrl, bool isEnabled) {
    if (iconUrl != null && iconUrl.isNotEmpty) {
      if (iconUrl.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            iconUrl,
            width: 28,
            height: 28,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.psychology,
              color: isEnabled
                  ? accentColor
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
              size: 28,
            ),
          ),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            iconUrl,
            width: 28,
            height: 28,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.psychology,
              color: isEnabled
                  ? accentColor
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
              size: 28,
            ),
          ),
        );
      }
    }
    return Icon(
      Icons.psychology,
      color: isEnabled
          ? accentColor
          : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
      size: 28,
    );
  }
}
