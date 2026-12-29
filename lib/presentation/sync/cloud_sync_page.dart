import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_sync_protocol/pyro_sync_protocol.dart';

import '../../../data/local/composite_cloud_sync_adapter.dart';
import '../../../data/local/isar_service.dart';
import '../../../generated/app_localizations.dart';
import '../settings/config_provider.dart';
import 'widgets/all_cloud_sync_status_section.dart';
import 'widgets/cloud_sync_status_section.dart';
import 'widgets/image_backup_widget.dart';
import 'widgets/local_export_widget.dart';

class CloudSyncPage extends ConsumerWidget {
  const CloudSyncPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    final syncHub = ref.watch(syncHubProvider);
    final providers = syncHub.registeredProviders;

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          loc.cloudSyncTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CloudSyncStatusSection(),
            const SizedBox(height: 28),
            _buildSectionTitle(context, loc.localBackup),
            const SizedBox(height: 16),
            const LocalExportWidget(),
            const SizedBox(height: 12),
            const ImageBackupWidget(),
            const SizedBox(height: 28),
            const AllCloudSyncStatusSection(),
            const SizedBox(height: 28),
            _buildSectionTitle(context, 'Backup Content'),
            const SizedBox(height: 16),
            _buildBackupContentSelector(context, ref),
            const SizedBox(height: 28),
            _buildSectionTitle(context, loc.cloudSyncService),
            const SizedBox(height: 16),
            if (providers.isEmpty)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    loc.noActiveCloudSyncServiceMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...providers.map(
                (provider) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildProviderCard(context, provider),
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderCard(
    BuildContext context,
    SyncProviderEntity provider,
  ) {
    final loc = AppLocalizations.of(context);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: provider.themeColor,
          child: Icon(provider.icon, color: Colors.white),
        ),
        title: Text(
          provider.titleBuilder(context),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: ElevatedButton.icon(
          onPressed: () => _testProviderConnection(context, provider),
          icon: const Icon(Icons.link),
          label: Text(loc.testConnectionButton),
        ),
      ),
    );
  }

  Future<void> _testProviderConnection(
    BuildContext context,
    SyncProviderEntity provider,
  ) async {
    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final result = await provider.testConnection();
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result
                ? loc.connectionSuccessMessage
                : loc.connectionFailedCheckCredentialsMessage,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.connectionFailedMessage}: $e'),
        ),
      );
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  Widget _buildBackupContentSelector(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Backup Collections'),
            subtitle: const Text('Sync your favorites and collections'),
            value: config.backupCollections,
            onChanged: (v) => notifier.setBackupCollections(v),
            secondary: const Icon(Icons.favorite),
          ),
          if (config.backupCollections)
            ListTile(
              title: const Text('Select Collections'),
              subtitle: Text(
                "${config.backupCollectionIds.isEmpty ? 'All' : config.backupCollectionIds.length} collections selected",
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showCollectionSelectionSheet(context, ref),
            ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Backup Downloaded Images'),
            subtitle: const Text('Sync all downloaded wallpapers to cloud'),
            value: config.backupDownloads,
            onChanged: (v) => notifier.setBackupDownloads(v),
            secondary: const Icon(Icons.download),
          ),
        ],
      ),
    );
  }

  void _showCollectionSelectionSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final collections =
        await ref.read(collectionRepositoryProvider).getAllCollections();
    final config = ref.read(configProvider);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Select Collections to Backup',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: collections.length,
                  itemBuilder: (context, index) {
                    final collection = collections[index];
                    final isSelected =
                        config.backupCollectionIds.contains(collection.id);
                    return CheckboxListTile(
                      title: Text(collection.name),
                      value: isSelected,
                      onChanged: (bool? value) {
                        final currentIds =
                            List<String>.from(config.backupCollectionIds);
                        if (value == true) {
                          currentIds.add(collection.id);
                        } else {
                          currentIds.remove(collection.id);
                        }
                        ref
                            .read(configProvider.notifier)
                            .setBackupCollectionIds(currentIds);
                        setState(() {});
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
