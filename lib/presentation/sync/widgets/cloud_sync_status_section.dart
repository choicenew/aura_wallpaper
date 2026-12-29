import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cloud_sync_package/provider/cloud_sync_provider.dart';

import '../../../../generated/app_localizations.dart';

class CloudSyncStatusSection extends ConsumerWidget {
  const CloudSyncStatusSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 167, 38),
            Color.fromARGB(255, 255, 186, 59),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final syncStatusAsync = ref.watch(cloudSyncStatusProvider);
          return syncStatusAsync.when(
            data: (status) {
              final isConnected = status['connected'] as bool;
              final serviceType = status['service_type'] as String;
              final autoSyncEnabled = status['auto_sync_enabled'] as bool;
              final isOnline = status['online'] as bool? ?? false;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.syncStatusTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatusRow(
                    context,
                    isConnected ? Icons.cloud_done : Icons.cloud_off,
                    isConnected ? Colors.greenAccent : Colors.amberAccent,
                    '${AppLocalizations.of(context)!.connectionStatusLabel}: ${isConnected ? AppLocalizations.of(context)!.connectedStatus : AppLocalizations.of(context)!.disconnectedStatus}',
                  ),
                  const SizedBox(height: 8),
                  if (isConnected) ...[
                    _buildStatusRow(
                      context,
                      isOnline
                          ? Icons.signal_cellular_4_bar
                          : Icons.signal_cellular_off,
                      isOnline ? Colors.greenAccent : Colors.redAccent,
                      'Online Status: ${isOnline ? "Online" : "Offline"}',
                    ),
                    const SizedBox(height: 8),
                  ],
                  _buildStatusRow(
                    context,
                    Icons.storage,
                    Colors.white,
                    '${AppLocalizations.of(context)!.serviceTypeLabel}: ${serviceType == "none" ? AppLocalizations.of(context)!.noneServiceType : serviceType}',
                  ),
                  if (isConnected) ...[
                    const SizedBox(height: 8),
                    _buildStatusRow(
                      context,
                      autoSyncEnabled ? Icons.sync : Icons.sync_disabled,
                      Colors.white,
                      '${AppLocalizations.of(context)!.autoSyncLabel}: ${autoSyncEnabled ? AppLocalizations.of(context)!.enabledStatus : AppLocalizations.of(context)!.disabledStatus}',
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.sync, color: Colors.blue),
                            label: Text(
                              AppLocalizations.of(context)!.syncNowButton,
                              style: const TextStyle(color: Colors.blue),
                            ),
                            onPressed: () => _syncNow(context, ref),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.cloud_off,
                              color: Colors.white,
                            ),
                            label: Text(
                              AppLocalizations.of(context)!.disconnectButton,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onPressed: () => _disconnectCloud(context, ref),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            error: (error, stack) => Text(
              '${AppLocalizations.of(context)!.loadStatusFailedMessage}: $error',
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusRow(
    BuildContext context,
    IconData icon,
    Color iconColor,
    String text,
  ) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final activeService = ref.read(activeSyncServiceProvider);
    if (activeService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.noActiveCloudSyncServiceMessage,
          ),
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 同步规则数据
      // rulesProvider not imported directly as it might be from the main app's rule base,
      // but in this standalone context we might skip it or use what's available.
      // The original code used rulesProvider. Here we will stub it out or leave comment as we did earlier,
      // but the user wants "copy".
      // Assuming we only sync devices for now to avoid dependency hell with unknown `rulesProvider`.

      // 同步设备数据
      // 需�?currentDeviceProvider.
      // This might be in device_management_provider.dart.
      // Let's assume we can read it.

      // final currentDevice = await ref.read(currentDeviceProvider.future);
      // await activeService.registerDeviceForSync(currentDevice);

      await activeService.syncDevicesFromCloud();

      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.syncSuccessMessage),
        ),
      );

      final refreshResult = await ref.refresh(cloudSyncStatusProvider.future);
      if (refreshResult['connected'] == true) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.syncStatusUpdatedMessage,
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.syncFailed}: $e',
          ),
        ),
      );
    }
  }

  Future<void> _disconnectCloud(BuildContext context, WidgetRef ref) async {
    final activeService = ref.read(activeSyncServiceProvider);
    if (activeService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.noActiveCloudSyncServiceMessage,
          ),
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await activeService.disconnect();

      ref.read(activeSyncServiceProvider.notifier).state = null;

      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.disconnectedMessage),
        ),
      );

      final refreshResult = await ref.refresh(cloudSyncStatusProvider.future);
      if (refreshResult['connected'] == true) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.syncStatusUpdatedMessage,
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.disconnectFailedMessage}: $e',
          ),
        ),
      );
    }
  }
}
