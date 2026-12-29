/// Domain 层接口：插件执行�?
/// 负责执行插件脚本并返回结�?
abstract class IPluginExecutor {
  /// 执行插件的方�?
  /// [pluginId] 插件标识�?
  /// [method] 要调用的方法名（�?'fetch', 'search'�?
  /// [query] 查询参数
  /// [params] 额外参数
  Future<Map<String, dynamic>> executePlugin({
    required String pluginId,
    required String method,
    String? query,
    Map<String, dynamic>? params,
  });
}
