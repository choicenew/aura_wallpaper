import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_sync_package/cloud_sync_package.dart';
import '../../../../generated/app_localizations.dart';
import 'package:purchase_package/purchase_state.dart';
import 'package:purchase_package/example_ui/pages/purchase_page.dart';

class LocalExportWidget extends ConsumerWidget {
  const LocalExportWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.teal,
          child: Icon(Icons.save_alt, color: Colors.white),
        ),
        title: Text(AppLocalizations.of(context)!.backupDatabase),
        subtitle: Text(AppLocalizations.of(context)!
            .exportData), // Using exportData or similar context
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _exportAllToLocal(context, ref),
      ),
    );
  }

  Future<void> _exportAllToLocal(BuildContext context, WidgetRef ref) async {
    final purchaseState = ref.read(purchaseStateProvider);
    if (!purchaseState.isPurchasedOrHasTempAccess()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PurchasePage()),
      );
      return;
    }

    final backupService = ref.read(backupRestoreServiceProvider);
    try {
      // 统一备份（数据库�?+ 设置）生成临时文�?
      final tempPath = await backupService.backupAll('');
      final file = File(tempPath);
      final bytes = await file.readAsBytes();

      // 通过 FilePicker 保存到本地（手机存储�?
      final result = await FilePicker.platform.saveFile(
        dialogTitle: AppLocalizations.of(context)!.selectDestination,
        fileName: 'aura_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        bytes: bytes,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );

      if (result != null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.exportSuccess(result)),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.exportFailed(e.toString())),
        ),
      );
    }
  }
}
