import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'package:pyro_purchase_core/pyro_purchase_core.dart';
import 'package:pyro_purchase_protocol/pyro_purchase_protocol.dart';
import 'package:pyro_purchase_ui/pyro_purchase_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../data/local/isar_cloud_sync_adapter.dart';
import '../../../data/local/isar_service.dart';
import '../../../data/local/shared_prefs_cloud_sync_adapter.dart';

class LocalExportWidget extends ConsumerWidget {
  const LocalExportWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.teal,
          child: Icon(Icons.save_alt, color: Colors.white),
        ),
        title: Text(loc.backupDatabase),
        subtitle: Text(loc.exportData),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _exportAllToLocal(context, ref),
      ),
    );
  }

  Future<void> _exportAllToLocal(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final commercialState =
        ref.read(commercialProvider).value ?? const CommercialState();

    if (!commercialState.hasActivePrivilege) {
      await CommercialPrivilegeSheet.show(
        context,
        uiConfig: CommercialUIConfig(
          sheetTitle: loc.msg_promo_vip_title,
          sheetSubtitle: loc.msg_promo_vip_desc,
          buyButtonText: loc.msg_promo_vip_action,
          itemConfigs: const [
            CommercialItemUIConfig(
              productId: VipProductIdToken.monthly,
              title: 'VIP Monthly',
              isDefaultSelected: true,
            ),
            CommercialItemUIConfig(
              productId: VipProductIdToken.lifetime,
              title: 'VIP Lifetime',
              badge: 'BEST',
            ),
          ],
        ),
        entitlementState: commercialState,
        onBuyProduct: (productId) async {
          try {
            await ref
                .read(purchaseEngineProvider.notifier)
                .purchaseNonConsumable(productId);
          } catch (e) {
            debugPrint('[LocalExportWidget] Purchase failed: $e');
          }
        },
        onWatchAd: () async {
          await AdsRewarded.show(
            onUserEarnedReward: (_) {
              ref.read(commercialProvider.notifier).grantTempAdFree(
                    DateTime.now().add(const Duration(days: 1)),
                  );
            },
          );
        },
        onRestorePurchases: () async {
          try {
            await ref.read(purchaseEngineProvider.notifier).restorePurchases();
          } catch (e) {
            debugPrint('[LocalExportWidget] Restore failed: $e');
          }
        },
      );
      return;
    }

    try {
      final isar = ref.read(isarInstanceProvider);
      final isarAdapter = IsarCloudSyncAdapter(isar);
      final prefsAdapter = SharedPrefsCloudSyncAdapter();

      final tables = await isarAdapter.exportAllTables();
      final prefs = await prefsAdapter.exportAllTables();

      final payload = <String, dynamic>{
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'tables': tables,
        'preferences': prefs,
      };
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(payload)));

      if (!context.mounted) return;
      final result = await FilePicker.platform.saveFile(
        dialogTitle: loc.selectDestination,
        fileName: 'aura_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        bytes: bytes,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );

      if (result != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.exportSuccess(result))),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.exportFailed(e.toString()))),
      );
    }
  }
}
