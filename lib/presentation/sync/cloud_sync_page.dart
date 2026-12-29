import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_sync_package/cloud_sync_package.dart';
import 'package:cloud_sync_package/provider/cloud_config_provider.dart';
import 'package:cloud_sync_package/provider/cloud_sync_provider.dart';
import '../settings/config_provider.dart';
import '../../../generated/app_localizations.dart';

import 'widgets/all_cloud_sync_status_section.dart';
import 'widgets/cloud_sync_status_section.dart';
import 'widgets/local_export_widget.dart';
import 'widgets/image_backup_widget.dart';
import '../../../data/local/isar_service.dart';

class CloudSyncPage extends ConsumerWidget {
  const CloudSyncPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.cloudSyncTitle,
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
            _buildSectionTitle(
              context,
              AppLocalizations.of(context)!.localBackup,
            ),
            const SizedBox(height: 16),
            const LocalExportWidget(),
            const SizedBox(height: 12),
            const ImageBackupWidget(),
            const SizedBox(height: 28),
            const AllCloudSyncStatusSection(),
            const SizedBox(height: 28),
            _buildSectionTitle(
              context,
              'Backup Content',
            ),
            const SizedBox(height: 16),
            _buildBackupContentSelector(context, ref),
            const SizedBox(height: 28),
            _buildSectionTitle(
              context,
              AppLocalizations.of(context)!.cloudSyncService,
            ),
            const SizedBox(height: 16),
            _buildWebDAVSection(context, ref.watch(webdavConfigProvider), ref),
            const SizedBox(height: 20),
            _buildOneDriveSection(
              context,
              ref.watch(oneDriveConfigProvider),
              ref,
            ),
            const SizedBox(height: 20),
            _buildGoogleDriveSection(
              context,
              ref.watch(googleDriveConfigProvider),
              ref,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildWebDAVSection(
    BuildContext context,
    Map<String, String> config,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.cloud_queue, color: Colors.white),
        ),
        title: Text(
          AppLocalizations.of(context)!.webDAVConfigTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.serverAddressLabel,
            hint: AppLocalizations.of(context)!.enterWebDAVServerAddressHint,
            initialValue: config['server_url'],
            icon: Icons.dns,
            onChanged: (value) {
              ref
                  .read(webdavConfigProvider.notifier)
                  .updateField('server_url', value);
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.usernameLabel,
            hint: AppLocalizations.of(context)!.enterWebDAVUsernameHint,
            initialValue: config['username'],
            icon: Icons.person,
            onChanged: (value) {
              ref
                  .read(webdavConfigProvider.notifier)
                  .updateField('username', value);
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.passwordLabel,
            hint: AppLocalizations.of(context)!.enterWebDAVPasswordHint,
            initialValue: config['password'],
            icon: Icons.lock,
            obscureText: true,
            onChanged: (value) {
              ref
                  .read(webdavConfigProvider.notifier)
                  .updateField('password', value);
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.syncFolderNameLabel,
            hint: AppLocalizations.of(context)!.enterSyncFolderNameHint,
            initialValue: config['folder_name'],
            icon: Icons.folder,
            onChanged: (value) {
              ref
                  .read(webdavConfigProvider.notifier)
                  .updateField('folder_name', value);
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _testWebDAVConnection(context, config),
            icon: const Icon(Icons.link),
            label: Text(AppLocalizations.of(context)!.testConnectionButton),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              backgroundColor: const Color.fromARGB(172, 250, 77, 25),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOneDriveSection(
    BuildContext context,
    Map<String, String> config,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.lightBlue,
          child: Icon(Icons.cloud, color: Colors.white),
        ),
        title: Text(
          AppLocalizations.of(context)!.oneDriveConfigTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          Text(
            AppLocalizations.of(context)!.oneDriveAuthDescription,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.syncFolderNameLabel,
            hint: AppLocalizations.of(context)!.enterSyncFolderNameHint,
            initialValue: config['folder_name'],
            icon: Icons.folder_shared,
            onChanged: (value) {
              ref
                  .read(oneDriveConfigProvider.notifier)
                  .updateField('folder_name', value);
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _authorizeOneDrive(context, config, ref),
            icon: const Icon(Icons.login),
            label: Text(AppLocalizations.of(context)!.authorizeLoginButton),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              backgroundColor: Colors.lightBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleDriveSection(
    BuildContext context,
    Map<String, String> config,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.add_to_drive_outlined, color: Colors.white),
        ),
        title: Text(
          AppLocalizations.of(context)!.googleDriveConfigTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          Text(
            AppLocalizations.of(context)!.googleDriveAuthDescription,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context,
            label: AppLocalizations.of(context)!.syncFolderNameLabel,
            hint: AppLocalizations.of(context)!.enterSyncFolderNameHint,
            initialValue: config['folder_name'],
            icon: Icons.folder_special,
            onChanged: (value) {
              ref
                  .read(googleDriveConfigProvider.notifier)
                  .updateField('folder_name', value);
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _authorizeGoogleDrive(context, config, ref),
            icon: const Icon(Icons.login),
            label: Text(AppLocalizations.of(context)!.authorizeLoginButton),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _testWebDAVConnection(
    BuildContext context,
    Map<String, String> config,
  ) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final webdavService = ProviderContainer().read(webdavSyncServiceProvider);

      await webdavService.initialize({
        'server_url': config['server_url'],
        'username': config['username'],
        'password': config['password'],
      });

      final result = await webdavService.connect({
        'server_url': config['server_url'],
        'username': config['username'],
        'password': config['password'],
      });

      if (!context.mounted) return;
      Navigator.of(context).pop();

      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.connectionSuccessMessage)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!
                  .connectionFailedCheckCredentialsMessage)),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                "${AppLocalizations.of(context)!.connectionFailedMessage}: $e")),
      );
    }
  }

  Future<void> _authorizeOneDrive(
    BuildContext context,
    Map<String, String> config,
    WidgetRef ref,
  ) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final onedriveService = ProviderContainer().read(
        onedriveSyncServiceProvider,
      );

      await onedriveService.initialize({
        'client_id': config['client_id'],
        'client_secret': config['client_secret'],
      });

      final result = await onedriveService.connect({
        'client_id': config['client_id'],
        'client_secret': config['client_secret'],
      });

      if (!context.mounted) return;
      Navigator.of(context).pop();

      if (result) {
        ref
            .read(activeSyncServiceProvider.notifier)
            .setActiveService(onedriveService);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.authorizationSuccessMessage)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!
                  .authorizationFailedCheckCredentialsMessage)),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                "${AppLocalizations.of(context)!.authorizationFailedMessage}: $e")),
      );
    }
  }

  Future<void> _authorizeGoogleDrive(
    BuildContext context,
    Map<String, String> config,
    WidgetRef ref,
  ) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final googleDriveService = ProviderContainer().read(
        googleDriveSyncServiceProvider,
      );

      await googleDriveService.initialize({
        'client_id': config['client_id'],
        'client_secret': config['client_secret'],
      });

      final result = await googleDriveService.connect({
        'client_id': config['client_id'],
        'client_secret': config['client_secret'],
      });

      if (!context.mounted) return;
      Navigator.of(context).pop();

      if (result) {
        ref
            .read(activeSyncServiceProvider.notifier)
            .setActiveService(googleDriveService);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.authorizationSuccessMessage)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!
                  .authorizationFailedCheckCredentialsMessage)),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                "${AppLocalizations.of(context)!.authorizationFailedMessage}: $e")),
      );
    }
  }

  Widget _buildTextField(
    BuildContext context, {
    required String label,
    required String hint,
    required String? initialValue,
    required IconData icon,
    bool obscureText = false,
    required ValueChanged<String> onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 20,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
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
            title: const Text("Backup Collections"),
            subtitle: const Text("Sync your favorites and collections"),
            value: config.backupCollections,
            onChanged: (v) => notifier.setBackupCollections(v),
            secondary: const Icon(Icons.favorite),
          ),
          if (config.backupCollections)
            ListTile(
              title: const Text("Select Collections"),
              subtitle: Text(
                  "${config.backupCollectionIds.isEmpty ? 'All' : config.backupCollectionIds.length} collections selected"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showCollectionSelectionSheet(context, ref),
            ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text("Backup Downloaded Images"),
            subtitle: const Text("Sync all downloaded wallpapers to cloud"),
            value: config.backupDownloads,
            onChanged: (v) => notifier.setBackupDownloads(v),
            secondary: const Icon(Icons.download),
          ),
        ],
      ),
    );
  }

  void _showCollectionSelectionSheet(
      BuildContext context, WidgetRef ref) async {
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
                child: Text("Select Collections to Backup",
                    style: Theme.of(context).textTheme.titleLarge),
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
                        // Force rebuild of sheet to show checkmark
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
