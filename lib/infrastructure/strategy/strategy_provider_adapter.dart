import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/services/strategy_provider.dart';
import 'services/strategy_service.dart';

part 'strategy_provider_adapter.g.dart';

/// 策略提供者适配�?
/// 使用 Riverpod 3 代码生成，自动创�?Provider
///
/// 这个适配器将 StrategyService 包装�?IStrategyProvider 接口
@riverpod
IStrategyProvider strategyProvider(Ref ref) {
  final strategyService = ref.watch(strategyServiceProvider);
  return _StrategyProviderAdapter(strategyService);
}

/// 内部适配器实�?
class _StrategyProviderAdapter implements IStrategyProvider {
  final StrategyService _strategyService;

  _StrategyProviderAdapter(this._strategyService);

  @override
  Future<Map<String, dynamic>> getWallpaperStrategy() async {
    return await _strategyService.executeStrategy();
  }

  @override
  Future<Map<String, dynamic>> getSearchStrategy(String? userQuery) async {
    final baseStrategy = await _strategyService.executeStrategy();

    if (userQuery != null && userQuery.isNotEmpty) {
      return {
        'query': userQuery,
        'params': baseStrategy['params'] ?? {},
      };
    }

    return baseStrategy;
  }
}
