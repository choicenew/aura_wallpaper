import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:translation_engine/translation_engine.dart'
    as translation_engine;

part 'translation_service.g.dart';

@riverpod
TranslationService translationService(Ref ref) {
  return TranslationService();
}

/// [Infrastructure Layer] Translation Proxy Service
///
/// This service acts as a bridge between the main application and the
/// unified `translation_engine` package. It manages the configuration
/// and exposes the core `translate` capability to the app and Hetu plugins.
class TranslationService {
  late final translation_engine.TranslationService _engine;

  TranslationService() {
    // Initialize the engine with default configuration.
    // In the future, we can map App Settings to TranslationConfig here.
    _engine = translation_engine.TranslationService(
      config: const translation_engine.TranslationConfig(
          // Default configs map to:
          // - Primary: Google
          // - Fallback strategy handled by engine
          ),
    );
  }

  /// 核心翻译接口 (Core Translation Interface)
  ///
  /// Proxies the call to the underlying engine.
  /// [text]: Text to translate.
  /// [targetLang]: Target language code (ISO-639-1).
  /// [sourceLang]: Source language code (defaults to 'auto').
  Future<String> translate(String text,
      {String? targetLang, String sourceLang = 'auto'}) async {
    if (text.isEmpty) return text;

    // [MOD] Default to system locale if not provided, instead of hardcoded 'zh-cn'
    // Note: In real app, we might want to use platform locale or app setting.
    // For now, let's default to 'en' or leave it to the caller to specify.
    // Actually, let's use 'en' as a safe default if null.
    final finalTarget = targetLang ?? 'en';

    try {
      // The engine handles provider fallback (Google -> MyMemory etc)
      // and connectivity checks internally.
      // We just need to ensure language codes match what the engine expects.
      final result = await _engine.translate(
        text,
        targetLanguage: finalTarget,
        sourceLanguage: sourceLang,
      );

      print(
          '[TranslationProxy] Translated: "$text" -> "$result" ($sourceLang->$finalTarget)');
      return result;
    } catch (e) {
      print('[TranslationProxy] Error: $e');
      // Fail gracefully by returning original text
      return text;
    }
  }
}
