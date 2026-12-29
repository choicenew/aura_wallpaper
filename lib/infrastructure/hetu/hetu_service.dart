import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/webview_service.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:hetu_script/hetu_script.dart';

import 'plugin_registry_binding.dart';
import 'package:pyro_hetu_script_engine/pyro_hetu_script_engine.dart';
import 'hetu_delegates.dart';

import 'package:aura_wallpaper/infrastructure/translation/translation_service.dart';

import 'package:aura_wallpaper/infrastructure/plugin_engine/smart_fetch_service.dart';
import '../../domain/repository/plugin_repository.dart';
import '../../domain/repository/wallpaper_repository.dart';
import '../../domain/repository/collection_repository.dart';

part 'hetu_service.g.dart';

@Riverpod(keepAlive: true)
HetuService hetuService(Ref ref) {
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  final wallpaperRepo = ref.watch(wallpaperRepositoryProvider);
  final collectionRepo = ref.watch(collectionRepositoryProvider);
  final translationService = ref.watch(translationServiceProvider);
  return HetuService(
      pluginRepo, wallpaperRepo, collectionRepo, translationService);
}

class HetuService {
  final PluginRepository _pluginRepository;
  final WallpaperRepository _wallpaperRepository;
  final CollectionRepository _collectionRepository;
  final TranslationService _translationService;
  late final PyroHetuEngine _engine;
  bool _isInitialized = false;

  Hetu get hetu => _engine.hetu;

  HetuService(this._pluginRepository, this._wallpaperRepository,
      this._collectionRepository, this._translationService);

  Future<void> init() async {
    if (_isInitialized) return;

    // Initialize core services
    final webviewService = WebViewService();
    await webviewService.initialize();

    // 智能抓取调度�?
    final smartFetchService = SmartFetchService(webviewService);

    // Create Delegates
    final webViewDelegate = AuraWebViewDelegate(smartFetchService);
    final userDelegate = AuraUserDelegate(
        _pluginRepository, _wallpaperRepository, _collectionRepository);
    final configDelegate = AuraConfigDelegate(_pluginRepository);
    final storageDelegate = AuraStorageDelegate();
    final translationDelegate = AuraTranslationDelegate(_translationService);

    // Initialize Engine
    _engine = PyroHetuEngine(
      webViewDelegate: webViewDelegate,
      userDelegate: userDelegate,
      configDelegate: configDelegate,
      storageDelegate: storageDelegate,
      translationDelegate: translationDelegate,
    );

    // Load SDK and Standards
    await _engine.init();

    // [Backward Compatibility] Bind NativeContext (Legacy)
    // Some old scripts might still rely on NativeContext global object
    // _engine.hetu.interpreter.bindExternalClass(NativeContextClassBinding());

    // Bind Plugin Registry (Host Specific)
    // _engine.hetu.interpreter.bindExternalClass(EngineBinding());

    _isInitialized = true;
  }

  void bindPluginRegistry(dynamic manager) {
    _engine.hetu.interpreter.bindExternalClass(PluginRegistryBinding(manager));
  }

  dynamic eval(String code, {String? module}) {
    return hetu.eval(code, module: module);
  }

  dynamic invoke(
    String funcName, {
    String? module,
    List<dynamic> positionalArgs = const [],
    Map<String, dynamic> namedArgs = const {},
  }) {
    return hetu.invoke(
      funcName,
      module: module,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
    );
  }

  Future<List<dynamic>?> getConfigSchema(String code) async {
    return null;
  }

  Future<List<dynamic>?> getPluginConfigSchema(String moduleId) async {
    try {
      final glueCode = '''
        import 'module:$moduleId' as plugin;
        var TargetClass;
        if (plugin.isMember('Source')) { // Check Source first
           TargetClass = plugin.Source;
        } else { // Fallback to Strategy
           TargetClass = plugin.Strategy;
        }
        var instance = TargetClass();
        instance.getConfigSchema();
      ''';
      final result = eval(glueCode);
      return result as List<dynamic>;
    } catch (e) {
      return null;
    }
  }
}
