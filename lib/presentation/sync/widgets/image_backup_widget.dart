import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:isar_community/isar.dart'; // Import for Isar queries
import '../../../../generated/app_localizations.dart';

import '../../../data/local/isar_service.dart';
import '../../../data/models/isar_wallpaper_model.dart';
import '../../../data/models/isar_collection_model.dart';

class ImageBackupWidget extends ConsumerStatefulWidget {
  const ImageBackupWidget({super.key});

  @override
  ConsumerState<ImageBackupWidget> createState() => _ImageBackupWidgetState();
}

class _ImageBackupWidgetState extends ConsumerState<ImageBackupWidget> {
  bool _isBackingUp = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.amber,
          child: Icon(Icons.image, color: Colors.white),
        ),
        title: Text(AppLocalizations.of(context)!.backupImages),
        subtitle: const Text(
            "Export downloaded wallpapers to ZIP"), // Fallback/Hardcoded for specific functionality description
        trailing: _isBackingUp
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: _isBackingUp ? null : _showImageBackupDialog,
      ),
    );
  }

  void _showImageBackupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.backupImages),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(AppLocalizations.of(context)!.backupAll),
              onTap: () {
                Navigator.pop(ctx);
                _backupImages(null);
              },
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.selectCollection),
              onTap: () {
                Navigator.pop(ctx);
                _showCollectionSelector();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCollectionSelector() async {
    final collections =
        await ref.read(collectionRepositoryProvider).getAllCollections();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView.builder(
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          return ListTile(
            title: Text(collection.name),
            onTap: () {
              Navigator.pop(ctx);
              _backupImages(collection.id);
            },
          );
        },
      ),
    );
  }

  Future<void> _backupImages(String? collectionId) async {
    setState(() => _isBackingUp = true);
    try {
      final isar = ref.read(isarInstanceProvider);

      List<IsarWallpaperModel> wallpapers = [];
      if (collectionId == null) {
        wallpapers = await isar.isarWallpaperModels.where().findAll();
      } else {
        final collection = await isar.isarCollectionModels
            .filter()
            .uuidEqualTo(collectionId)
            .findFirst();

        if (collection != null) {
          final urls = collection.wallpaperUrls;
          final allWps = await isar.isarWallpaperModels.where().findAll();
          wallpapers = allWps.where((w) => urls.contains(w.url)).toList();
        }
      }

      if (wallpapers.isEmpty) {
        throw Exception("No images found to backup.");
      }

      final encoder = ZipFileEncoder();
      final tempDir = await getTemporaryDirectory();
      final zipPath = path.join(tempDir.path,
          'images_backup_${DateTime.now().millisecondsSinceEpoch}.zip');
      encoder.create(zipPath);

      int count = 0;
      for (final wp in wallpapers) {
        final localP = wp.localPath;
        if (localP != null && localP.isNotEmpty) {
          final file = File(localP);
          if (await file.exists()) {
            final fileName = path.basename(localP);
            encoder.addFile(file, fileName);
            count++;
          }
        }
      }
      encoder.close();

      if (count == 0) {
        throw Exception("No local files found.");
      }

      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: AppLocalizations.of(context)!.backupImages,
        fileName: 'aura_images_${DateTime.now().millisecondsSinceEpoch}.zip',
        allowedExtensions: ['zip'],
        type: FileType.custom,
      );

      if (savePath != null) {
        await File(zipPath).copy(savePath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(AppLocalizations.of(context)!.imagesBackedUp(count))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("${AppLocalizations.of(context)!.exportFailed(e)}")),
        );
      }
    } finally {
      setState(() => _isBackingUp = false);
    }
  }
}
