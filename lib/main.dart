import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pyro_ads_hub/pyro_ads_hub.dart';
import 'data/local/isar_service.dart';
import 'data/local/isar_cloud_sync_adapter.dart';
import 'data/local/shared_prefs_cloud_sync_adapter.dart';
import 'data/local/composite_cloud_sync_adapter.dart';
import 'infrastructure/background/background_service.dart';
import 'infrastructure/services/bootstrap_service.dart';
import 'infrastructure/plugin_engine/plugin_manager.dart';
import 'infrastructure/js/js_plugin_executor.dart';
import 'infrastructure/services/magma_bridge_service.dart';
import 'infrastructure/ads/aura_house_ad_adapter.dart';
import 'presentation/main_screen.dart';
import 'presentation/settings/config_provider.dart';
import 'presentation/home/feed_notifier.dart';
import 'presentation/language/provider/language_provider.dart';
import 'config/ad_config.dart';
import 'config/app_theme.dart';
import 'generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Infrastructure initialization
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase init warning: $e");
  }

  // 2. Database initialization
  final isar = await IsarService.init();

  final container = ProviderContainer(
    overrides: [
      isarInstanceProvider.overrideWithValue(isar),
    ],
  );

  // Register unified cloud sync adapter in SyncHub
  container.read(syncHubProvider).registerAdapter(
        CompositeCloudSyncAdapter([
          IsarCloudSyncAdapter(isar),
          SharedPrefsCloudSyncAdapter(),
        ]),
      );

  // 3. JS plugin runtime executor initialization
  container.read(jsSourceExecutorProvider);
  debugPrint("[main] JS plugin runtime executor initialized.");

  // 4. Bootstrap default JS plugins (first run only)
  await container.read(bootstrapServiceProvider).seedDefaultPlugins();

  // 5. Load enabled plugins from DB into JS runtimes
  await container.read(pluginManagerProvider).loadAllPlugins();

  // 6. Initialize ads hub and remaining services
  defaultAdsHub.setProductionConfig(defaultAdsConfig);
  defaultAdsHub.register(AuraHouseAdAdapter());

  container.read(magmaBridgeServiceProvider).initialize();

  await BackgroundService.init();

  // 7. Preload initial feed in background
  container.read(feedProvider.notifier).init();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const AuraApp(),
    ),
  );
}

class AuraApp extends ConsumerWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).value;

    return MaterialApp(
      title: 'Aura Wallpaper',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      themeMode: AppTheme.getThemeMode(config.themeMode),
      theme: AppTheme.lightTheme(config.accentColor),
      darkTheme: AppTheme.darkTheme(config.accentColor),
      home: const MainScreen(),
    );
  }
}
