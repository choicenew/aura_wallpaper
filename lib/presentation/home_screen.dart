import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import 'package:aura_wallpaper/infrastructure/platform/wallpaper/wallpaper_service.dart';
import '../domain/usecases/get_next_wallpaper_use_case.dart';
import 'plugin_screen.dart';
import 'settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isLoading = false;
  String? _currentWallpaperUrl;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    await ref.read(pluginManagerProvider).loadAllPlugins();
  }

  Future<void> _fetchAndSetWallpaper() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use the use case which handles the new plugin architecture
      final wallpaper =
          await ref.read(getNextWallpaperUseCaseProvider).execute();

      if (wallpaper.url.isNotEmpty) {
        setState(() {
          _currentWallpaperUrl = wallpaper.url;
        });

        // Process wallpaper (download and set)
        await ref
            .read(wallpaperServiceProvider)
            .processWallpaper(wallpaper.url, wallpaper.sourceName);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Wallpaper updated!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plugin returned no URL.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching wallpaper: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aura Wallpaper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_currentWallpaperUrl != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    _currentWallpaperUrl!,
                    height: 300,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wallpaper, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No wallpaper found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add a plugin source to get started',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PluginScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_link),
                    label: const Text('Add Source'),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchAndSetWallpaper,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: Text(_isLoading ? 'Fetching...' : 'Refresh Wallpaper'),
            ),
          ],
        ),
      ),
    );
  }
}
