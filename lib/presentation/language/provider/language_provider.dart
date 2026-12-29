import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/locale_service.dart';

// 1. LocaleState 类不再需要，可以直接删除�?

// 2. �?LocaleNotifier �?StateNotifier 重构�?AsyncNotifier
class LocaleNotifier extends AsyncNotifier<Locale> {
  // build 方法用于提供初始状�?
  // 它必须是异步的，并且会在 Provider 第一次被读取时执�?
  @override
  Future<Locale> build() async {
    final localeService = ref.watch(localeServiceProvider);
    final savedConfig = await localeService.loadConfig();

    // 如果有保存的配置，则返回它，否则返回默认�?
    return savedConfig?.locale ?? const Locale('en', 'US');
  }

  // 3. 添加一个公共方法来更新状�?
  Future<void> updateLocale(Locale newLocale) async {
    // 读取 service
    final localeService = ref.read(localeServiceProvider);

    // �?UI 状态设置为新值�?
    // AsyncValue.data 表示一个成功的状�?
    state = AsyncValue.data(newLocale);

    // 异步地将新设置保存到存储�?
    await localeService.saveConfig(newLocale.languageCode, newLocale.countryCode);
  }
}

// 4. �?StateNotifierProvider 更新�?AsyncNotifierProvider
final localeProvider = AsyncNotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});

// 5. LocaleProvider (ChangeNotifier) �?legacyLocaleProvider 不再需要，可以完全删除�
