import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../settings/config_provider.dart';
import 'package:pyro_config_local/pyro_config_local.dart';

class ShadowSystemScreen extends ConsumerStatefulWidget {
  const ShadowSystemScreen({super.key});

  @override
  ConsumerState<ShadowSystemScreen> createState() => _ShadowSystemScreenState();
}

class _ShadowSystemScreenState extends ConsumerState<ShadowSystemScreen> {
  bool _isSyncing = false;

  Future<void> _handleBackup() async {
    setState(() => _isSyncing = true);
    try {
      final service = ref.read(configBackupServiceProvider);
      await service.initialize();
      await service.backupAllConfigs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup successful!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _handleRestore() async {
    setState(() => _isSyncing = true);
    try {
      final service = ref.read(configBackupServiceProvider);
      await service.initialize();
      final versions = await service.getBackupVersions();
      if (versions.isEmpty) {
        throw StateError('No backup found.');
      }
      await service.restoreAllConfigs(versions.last['path'] as String);
      // Force refresh config after restore
      await ref.read(configProvider.notifier).loadConfig();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restore successful!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Shadow System',
            style: TextStyle(color: colorScheme.onSurface)),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Identity Section
          _buildSectionHeader(context, "Identity Integrity"),
          _buildInfoTile(context, "Shadow ID", config.shadowId ?? "Unknown",
              Icons.fingerprint),
          const SizedBox(height: 20),

          // Cloud Sync Section
          _buildSectionHeader(context, "Cloud Synchronization"),
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (_isSyncing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16.0),
                      child: LinearProgressIndicator(),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isSyncing ? null : _handleBackup,
                        icon: const Icon(Icons.cloud_upload),
                        label: const Text("Backup"),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isSyncing ? null : _handleRestore,
                        icon: const Icon(Icons.cloud_download),
                        label: const Text("Restore"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sync your settings and plugins securely.",
                    style: TextStyle(
                        color: colorScheme.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Privacy Section
          _buildSectionHeader(context, "Data Privacy"),
          const Text(
            "Your Shadow ID is generated locally. Cloud backups are encrypted. No personal data is shared with third parties.",
            style: TextStyle(color: Colors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      BuildContext context, String title, String value, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: colorScheme.onSurfaceVariant, fontSize: 12)),
              Text(value,
                  style: TextStyle(
                      color: colorScheme.onSurface,
                      fontFamily: "Monospace",
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
