import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'data/local/isar_service.dart';
import 'infrastructure/background/background_service.dart';
import 'presentation/main_screen.dart';
import 'config/ad_config.dart';
import 'config/app_theme.dart';
import 'infrastructure/services/bootstrap_service.dart';
import 'infrastructure/plugin_engine/plugin_manager.dart';
import 'infrastructure/hetu/hetu_service.dart';
import 'presentation/settings/config_provider.dart';
import 'package:cloud_sync_package/cloud_sync_package.dart';
import 'data/local/isar_cloud_sync_adapter.dart';
import 'data/local/shared_prefs_cloud_sync_adapter.dart';
import 'data/local/composite_cloud_sync_adapter.dart';
import 'generated/app_localizations.dart';
import 'presentation/home/feed_notifier.dart';
import 'package:magma_ads_package/magma.dart'; // For Magma class
import 'infrastructure/services/magma_bridge_service.dart';
import 'infrastructure/ads/aura_house_ad_adapter.dart';
import 'presentation/language/provider/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 基础设施初始�?
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase init warning: $e");
  }

  // 2. 数据库初始化 (这是所有数据的源头)
  final isar = await IsarService.init();

  final container = ProviderContainer(
    overrides: [
      isarInstanceProvider.overrideWithValue(isar),
      cloudSyncConfigProvider.overrideWithValue(
        CloudSyncConfig(
          database: CompositeCloudSyncAdapter([
            IsarCloudSyncAdapter(isar),
            SharedPrefsCloudSyncAdapter(),
          ]),
          environment: const CloudSyncEnvironment.defaults(),
        ),
      ),
    ],
  );

  // 3. Hetu 虚拟机初始化 (注册 Bindings)
  await container.read(hetuServiceProvider).init();
  print("�?[main] Hetu VM initialized.");

  // 4. Bootstrap (仅首次运�?
  // 负责�?Assets 里的插件写入文件系统，并【写入数据库�?
  await container.read(bootstrapServiceProvider).seedDefaultPlugins();

  // 5. 插件加载 (从数据库读取 -> 加载进内�?
  // 此时数据库里一定有数据�?(要么是Bootstrap刚写的，要么是以前存�?
  await container.read(pluginManagerProvider).loadAllPlugins();

  // 6. 启动其他服务
  // 6. 启动其他服务
  // [MODIFIED] Initialize Magma Ads with House Adapter
  await Magma.initialize(
    defaultMagmaConfig,
    houseAdapter: AuraHouseAdAdapter(),
  );
  // await MobileAds.instance.initialize(); // Magma does this internally usually, but safe to keep if unsure
  // await AdManager.registerNativeAdFactories(); // Legacy? If Magma handles native, this might be needed or not. Keep for safety if Magma doesn't replace Native factories yet.

  // [NEW] Wire up AuraMasterEngine -> Magma Strategy via Bridge Service
  container.read(magmaBridgeServiceProvider).initialize();

  await BackgroundService.init();

  // 7. 预加载首�?Feed (Start loading feed in background)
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
