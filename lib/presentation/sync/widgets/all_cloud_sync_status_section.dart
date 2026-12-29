import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_sync_protocol/pyro_sync_protocol.dart';

import '../../../../generated/app_localizations.dart';
import '../../../data/local/composite_cloud_sync_adapter.dart';

class AllCloudSyncStatusSection extends ConsumerStatefulWidget {
  const AllCloudSyncStatusSection({super.key});

  @override
  ConsumerState<AllCloudSyncStatusSection> createState() =>
      _AllCloudSyncStatusSectionState();
}

class _AllCloudSyncStatusSectionState
    extends ConsumerState<AllCloudSyncStatusSection> {
  final Map<Type, bool> _providerStatus = {};
  final Map<Type, Object> _providerErrors = {};
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkProviders());
  }

  Future<void> _checkProviders() async {
    final providers = ref.read(syncHubProvider).registeredProviders;
    if (providers.isEmpty || _isChecking) return;

    setState(() {
      _isChecking = true;
      _providerErrors.clear();
    });

    for (final provider in providers) {
      try {
        final ok = await provider.testConnection();
        if (mounted) {
          setState(() => _providerStatus[provider.entityToken] = ok);
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _providerStatus[provider.entityToken] = false;
            _providerErrors[provider.entityToken] = e;
          });
        }
      }
    }

    if (mounted) {
      setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final syncHub = ref.watch(syncHubProvider);
    final providers = syncHub.registeredProviders;
    final moduleIds = syncHub.registeredModuleIds;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF5858), Color(0xFFF9B16E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.allServicesStatusTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc.allServicesStatusSubtitle,
                      style:
                          const TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              if (providers.isNotEmpty)
                IconButton(
                  onPressed: _isChecking ? null : _checkProviders,
                  icon: _isChecking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (providers.isEmpty && moduleIds.isEmpty)
            Text(
              loc.disconnectedStatus,
              style: const TextStyle(color: Colors.white70),
            )
          else ...[
            ...providers.map(
              (provider) => _buildProviderStatusRow(context, provider),
            ),
            ...moduleIds.map(
              (moduleId) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.storage, color: Colors.white, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        moduleId,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.check_circle,
                      color: Colors.greenAccent,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProviderStatusRow(
    BuildContext context,
    SyncProviderEntity provider,
  ) {
    final loc = AppLocalizations.of(context);
    final isConnected = _providerStatus[provider.entityToken] ?? false;
    final hasError = _providerErrors.containsKey(provider.entityToken);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(provider.icon, color: Colors.white, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              provider.titleBuilder(context),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (hasError)
            const Icon(Icons.error, color: Colors.redAccent, size: 24)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  isConnected ? Icons.check_circle : Icons.cancel,
                  color: isConnected ? Colors.greenAccent : Colors.white70,
                  size: 24,
                ),
                Text(
                  isConnected ? loc.connectedStatus : loc.disconnectedStatus,
                  style: TextStyle(
                    color: isConnected ? Colors.greenAccent : Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
