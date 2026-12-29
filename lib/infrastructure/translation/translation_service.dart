import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:pyro_api_translate/pyro_api_translate.dart'
    as api_translate;

part 'translation_service.g.dart';

@riverpod
TranslationService translationService(Ref ref) {
  return TranslationService();
}

/// [Infrastructure Layer] Translation Proxy Service
///
/// This service acts as a bridge between the main application and the
/// unified `pyro_api_translate` package. It manages the configuration
/// and exposes the core `translate` capability to the app and JS plugins.
class TranslationService {
  late final api_translate.TranslationService _engine;

  TranslationService() {
    // Initialize the engine with default configuration.
    // In the future, we can map App Settings to TranslationConfig here.
    _engine = api_translate.TranslationService(
      config: const api_translate.TranslationConfig(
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

    // Default to 'en' if not provided.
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

      debugPrint(
          '[TranslationProxy] Translated: "$text" -> "$result" ($sourceLang->$finalTarget)');
      return result;
    } catch (e) {
      debugPrint('[TranslationProxy] Error: $e');
      // Fail gracefully by returning original text
      return text;
    }
  }
}
