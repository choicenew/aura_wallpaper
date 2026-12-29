import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_sync_ui/pyro_sync_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../data/local/composite_cloud_sync_adapter.dart';

class CloudSyncStatusSection extends ConsumerStatefulWidget {
  const CloudSyncStatusSection({super.key});

  @override
  ConsumerState<CloudSyncStatusSection> createState() =>
      _CloudSyncStatusSectionState();
}

class _CloudSyncStatusSectionState
    extends ConsumerState<CloudSyncStatusSection> {
  bool _isSyncing = false;
  bool? _lastConnectionOk;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final syncHub = ref.watch(syncHubProvider);
    final providers = syncHub.registeredProviders;
    final hasProviders = providers.isNotEmpty;
    final isConnected = _lastConnectionOk ?? false;

    final statusText = hasProviders
        ? '${loc.connectionStatusLabel}: ${isConnected ? loc.connectedStatus : loc.disconnectedStatus} (${providers.length})'
        : '${loc.serviceTypeLabel}: ${loc.noneServiceType}';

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
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.syncStatusTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          SyncStatusWidget(
            isSyncing: _isSyncing,
            statusText: statusText,
            onSyncNow: _isSyncing ? null : () => _syncNow(context),
          ),
          const SizedBox(height: 12),
          _buildStatusRow(
            Icons.storage,
            Colors.white,
            '${loc.serviceTypeLabel}: ${hasProviders ? providers.map((p) => p.titleBuilder(context)).join(', ') : loc.noneServiceType}',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(IconData icon, Color iconColor, String text) {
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

  Future<void> _syncNow(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    final providers = ref.read(syncHubProvider).registeredProviders;
    if (providers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.noActiveCloudSyncServiceMessage)),
      );
      return;
    }

    setState(() => _isSyncing = true);
    try {
      bool anyConnected = false;
      for (final provider in providers) {
        final ok = await provider.testConnection();
        if (ok) anyConnected = true;
      }

      if (!context.mounted) return;
      setState(() => _lastConnectionOk = anyConnected);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            anyConnected
                ? loc.syncSuccessMessage
                : loc.connectionFailedCheckCredentialsMessage,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc.syncFailed}: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }
}
