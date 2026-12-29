import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../infrastructure/translation/translation_service.dart';
import '../language/provider/language_provider.dart';

class TranslatedText extends ConsumerStatefulWidget {
  final String text;
  final TextStyle? style;
  final bool enabled;

  const TranslatedText(this.text, {super.key, this.style, this.enabled = true});

  @override
  ConsumerState<TranslatedText> createState() => _TranslatedTextState();
}

class _TranslatedTextState extends ConsumerState<TranslatedText> {
  String? _translatedText;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _triggerTranslation();
    }
  }

  @override
  void didUpdateWidget(covariant TranslatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _translatedText = null;
      if (widget.enabled) _triggerTranslation();
    }
  }

  Future<void> _triggerTranslation() async {
    final service = ref.read(translationServiceProvider);

    // Get current locale from provider
    final locale = ref.read(localeProvider).value;
    if (locale == null) return;

    final target = locale.languageCode;

    // Check if translation is needed (e.g., source is English and user is not in English)
    // You can customize this logic or move it to a policy service later
    if (target.startsWith('en')) {
      return;
    }

    try {
      final result = await service.translate(widget.text, targetLang: target);
      if (mounted && result != widget.text) {
        setState(() {
          _translatedText = result;
        });
      }
    } catch (e) {
      // Ignore errors, keep original
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _translatedText ?? widget.text,
      style: widget.style,
      overflow: TextOverflow.ellipsis,
    );
  }
}
