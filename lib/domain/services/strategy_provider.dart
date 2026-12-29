/// Domain 层接口：策略提供�?
/// Riverpod 3 会自动生�?strategyProvider.g.dart
///
/// 使用方式:
/// - Infrastructure 层实现这个方�?
/// - UseCase 依赖这个接口，通过 @riverpod 注解自动生成
abstract class IStrategyProvider {
  /// 获取下一张壁纸的策略参数
  Future<Map<String, dynamic>> getWallpaperStrategy();

  /// 获取搜索策略参数
  Future<Map<String, dynamic>> getSearchStrategy(String? userQuery);
}
