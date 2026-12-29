# Hetu 调试血泪史与二次开发指南

> 完整记录所有遇到的错误、解决过程和经验教训

---

## 📅 问题演进时间线

### 第一阶段：模块导入失败

#### 错误 A1: `Undefined identifier [HttpClient]`

**尝试的代码：**
```hetu
import { HttpClient } from 'module:http';

class Source {
  var client = HttpClient();  // ❌ 报错
}
```

**错误日志：**
```
Line: 7, Column: 14
Runtime error: undefined
Message: Undefined identifier [HttpClient].
```

**错误原因分析：**
- Hetu 0.4.2 的 `import { ... } from 'module:...'` 语法对 external class 支持有限
- 模块虽然加载了，但 `HttpClient` 没有被正确导出到导入命名空间

**尝试的修复 1：** 改用命名空间导入
```hetu
import 'module:http' as http;
var client = http.HttpClient();  // ❌ 仍然报错
```

**结果：** 失败，仍然是 `Undefined identifier [HttpClient]`

**尝试的修复 2：** 使用默认导入
```hetu
import 'module:http';
var client = HttpClient();  // ❌ 进入下一个错误
```

**结果：** 进入错误 A2

---

#### 错误 A2: `Bad state: No element`

**错误日志：**
```
Line: 1, Column: 1
Runtime error: extern
Message: Bad state: No element
```

**错误位置：** 插件加载时，第 1 行（`import 'module:http'`）

**错误原因：**
- `import 'module:http'` 触发 Hetu 在编译时查找 `http` 模块
- 使用 `compile + loadBytecode` 时，模块注册可能晚于脚本编译
- Hetu 内部的模块查找集合为空，导致 `.first` 或类似操作抛出 `No element`

**尝试的修复 3：** 改变模块加载方式
```dart
// ❌ 尝试用 eval 加载
hetu.eval(httpSource, moduleName: 'http');
```

**结果：** 
- 编译错误：`The named parameter 'moduleName' isn't defined`
- Hetu 0.4.2 的 `eval` 不接受 `moduleName` 参数（与某些文档不符）

**最终解决方案：**
```hetu
// ✅ 直接声明 external class
external class HttpClient {
  construct(options);
  fun get_req(path, {options, queryParameters});
}

class Source {
  var client = HttpClient();  // ✅ 成功！
}
```

**关键经验：**
- **不要依赖模块导入 external class**
- External class 通过 `bindExternalClass` 全局注册后可直接使用
- 在脚本中声明只是告诉编译器"这个类存在"

---

### 第二阶段：异步处理错误

#### 错误 B1: `NoSuchMethodError: Future has no method '[]'`

**尝试的代码：**
```hetu
fun search(query, page) {
  var res = await client.get_req(url);
  if (res['statusCode'] == 200) {  // ❌ 报错
    return res['data']['images'];
  }
}
```

**错误日志：**
```
Runtime error: extern
Message: NoSuchMethodError: Class 'Future<HttpResponse>' has no instance method '[]'.
Receiver: Instance of 'Future<HttpResponse>'
Tried calling: []("statusCode")
```

**错误原因：**
- Hetu 的 `await` 不能正确解包 Dart `Future`
- `res` 实际上是 `Future<HttpResponse>`，而非 `HttpResponse`
- 尝试在 Future 对象上使用 `[]` 访问符

**尝试的修复 1：** 在 Dart 侧 await
```dart
// ❌ 在 SearchService 中添加处理
final result = await _hetuService.eval(glueCode);
if (result is Future) {
  return await result;
}
```

**结果：** 仍然失败，因为错误发生在 Hetu 脚本内部

**尝试的修复 2：** 改用 `.then()` 但仍用 `[]` 访问
```hetu
return client.get_req(url).then((res) {
  if (res['statusCode'] == 200) {  // ❌ 仍然报错
    return res['data']['images'];
  }
});
```

**错误原因：** 属性访问语法错误（见错误 B2）

---

#### 错误 B2: 对象属性访问语法错误

**错误代码：**
```hetu
if (res['statusCode'] == 200) {  // ❌ 错误：对象属性不能用 []
  return res['data']['images'];
}
```

**正确代码：**
```hetu
if (res.statusCode == 200) {  // ✅ 对象属性用 .
  return res.data['images'];  // ✅ Map 才用 []
}
```

**关键规则：**
- **对象属性：** `object.property`
- **Map/数组：** `map['key']` 或 `array[index]`

---

### 第三阶段：调试输出错误

#### 错误 C1: `Undefined identifier [toString]`

**尝试的代码：**
```hetu
print('DEBUG: res type: ' + res.toString());      // ❌ 报错
print('DEBUG: statusCode: ' + res.statusCode.toString());  // ❌ 报错
```

**错误日志：**
```
Line: 24, Column: 39
Runtime error: undefined
Message: Undefined identifier [toString].
```

**错误原因：**
- Hetu 0.4.2 的对象没有内置 `toString()` 方法
- 字符串拼接 `+` 也不支持自动类型转换

**正确做法：**
```hetu
// ✅ 分开打印
print('DEBUG: Response received');
print('DEBUG: statusCode = ');
print(res.statusCode);
```

---

### 第四阶段：API 调用错误

#### 错误 D1: `DioException [bad response]: 404`

**错误代码：**
```hetu
var url = 'https://api.waifu.im/search?included_tags=${query}&is_nsfw=false';
```

**错误日志：**
```
DioException [bad response]: This exception was thrown because the response has a status code of 404
```

**错误原因：**
- waifu.im API 的参数格式不正确
- 正确的格式应该是 `?many=true`

**正确代码：**
```hetu
var url = 'https://api.waifu.im/search?many=true';
```

---

## 🚨 完整的"不要做"清单

### 1. 模块导入相关

❌ **不要** 使用：
```hetu
import 'module:http';
import 'module:http' as http;
import { HttpClient } from 'module:http';
```

✅ **应该** 使用：
```hetu
external class HttpClient {
  construct(options);
  fun get_req(path, {options, queryParameters});
}
```

---

### 2. 异步操作相关

❌ **不要** 使用 `await`：
```hetu
var res = await client.get_req(url);
print(res.statusCode);
```

✅ **应该** 使用 `.then()`：
```hetu
return client.get_req(url).then((res) {
  print(res.statusCode);
  return res.data;
});
```

---

### 3. 属性访问相关

❌ **不要** 混淆语法：
```hetu
var code = res['statusCode'];  // ❌ 对象属性不能用 []
var data = res.data.images;    // ❌ Map 不能用 .
```

✅ **应该** 区分对待：
```hetu
var code = res.statusCode;       // ✅ 对象属性用 .
var images = res.data['images']; // ✅ Map 用 []
```

---

### 4. 字符串操作相关

❌ **不要** 调用 `toString()`：
```hetu
print('Value: ' + myVar.toString());
```

✅ **应该** 直接打印：
```hetu
print('Value:');
print(myVar);
```

---

### 5. 模块加载相关（Dart 侧）

❌ **不要** 用 `eval` 加载模块：
```dart
hetu.eval(httpSource, moduleName: 'http');  // 参数不存在
```

✅ **应该** 用 `compile + loadBytecode`：
```dart
final httpBytes = hetu.compile(httpSource);
hetu.loadBytecode(bytes: httpBytes, moduleName: 'http');
```

---

## ✅ 二次开发检查清单

### 新增插件时必须检查：

#### Phase 1: 脚本编写

- [ ] **1.1** 是否直接声明了所需的 `external class`？
- [ ] **1.2** 是否避免使用 `import 'module:...'`？
- [ ] **1.3** 异步操作是否使用 `.then()` 而非 `await`？
- [ ] **1.4** 对象属性访问是否用 `.`，Map 访问是否用 `[]`？
- [ ] **1.5** 是否避免调用 `toString()`？
- [ ] **1.6** 是否正确导出了类：`export { ClassName }`？

#### Phase 2: Dart 绑定

- [ ] **2.1** 是否创建了对应的 Dart 类？
- [ ] **2.2** 是否创建了 `XXXClassBinding extends HTExternalClass`？
- [ ] **2.3** 是否实现了 `memberGet`（构造函数）？
- [ ] **2.4** 是否实现了 `instanceMemberGet`（实例方法）？
- [ ] **2.5** 是否在 `HetuService.init()` 中注册了绑定？
- [ ] **2.6** 绑定注册是否在模块加载**之前**？

#### Phase 3: 测试验证

- [ ] **3.1** 是否更新了 `BootstrapService` 的版本号？
- [ ] **3.2** 是否清除了应用数据或重新安装？
- [ ] **3.3** 日志中是否显示 `✅ [PluginManager] Loaded X/X plugin modules`？
- [ ] **3.4** 是否看到 `📦 Module registered: your.plugin.name`？
- [ ] **3.5** 是否测试了实际的 HTTP 请求？
- [ ] **3.6** 是否验证了返回数据的格式？

---

## 🔍 标准调试工作流

### 当遇到错误时，按此流程排查：

```
┌─────────────────────────────────────┐
│  1. 查看完整的错误日志                 │
│     - 错误类型（extern/undefined）    │
│     - 错误位置（文件、行号、列号）      │
│     - 错误消息                       │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  2. 定位错误类型                      │
│     Runtime error: extern           │
│     → 可能是 Future 处理或属性访问    │
│                                     │
│     Runtime error: undefined        │
│     → 可能是标识符未定义或语法错误    │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  3. 对照"常见错误汇总"                 │
│     - 检查是否在已知错误列表中        │
│     - 应用对应的解决方案             │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  4. 添加调试输出                      │
│     print('=== DEBUG ===');         │
│     print(variableName);            │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  5. 更新 Bootstrap 版本号             │
│     bootstrapped_vXX_release        │
│     XX = XX + 1                     │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  6. 热重启应用                        │
│     - 观察新的日志输出                │
│     - 验证修复是否生效                │
└──────────────┬──────────────────────┘
               ↓
┌─────────────────────────────────────┐
│  7. 记录新发现的问题                  │
│     - 更新此文档                     │
│     - 分享给团队                     │
└─────────────────────────────────────┘
```

---

## 🎯 核心原则总结

### 原则 1: 简单优先
- 不要过度依赖模块系统
- 直接声明 external class
- 避免复杂的导入语法

### 原则 2: 显式优于隐式
- 明确使用 `.then()` 而非依赖 `await`
- 明确区分对象属性（`.`）和 Map（`[]`）
- 明确在 Dart 侧处理 Future

### 原则 3: 先绑定后加载
- 顺序：`hetu.init()` → `bindExternalClass()` → `loadBytecode()`
- 绝不在模块加载前使用

### 原则 4: 调试友好
- 使用简单的 `print()` 输出
- 分步打印，避免复杂表达式
- 保留调试代码直到功能稳定

### 原则 5: 版本控制
- 每次修改脚本必须更新 bootstrap 版本
- 使用语义化版本号
- 记录每次版本的修改内容

---

## 📊 Hetu 0.4.2 的特殊限制

### 已确认的限制：

1. **模块系统对 external class 的导出支持有限**
   - `import` 语法在动态加载场景下不可靠
   - 推荐直接声明而非导入

2. **`await` 不能正确处理 Dart Future**
   - 返回的仍是 Future 对象
   - 必须使用 `.then()` 回调

3. **对象没有内置 `toString()`**
   - 不能用于字符串拼接
   - 只能直接 `print()`

4. **`eval` 的 `moduleName` 参数不存在**
   - 文档可能过时
   - 必须使用 `compile + loadBytecode`

5. **类型系统较宽松**
   - 错误在运行时才暴露
   - 需要充分测试

---

## 🚀 性能与优化建议

### 1. 避免重复编译
```dart
// 缓存编译结果
final _compiledCache = <String, List<int>>{};

List<int> compileScript(String code) {
  return _compiledCache.putIfAbsent(
    code, 
    () => hetu.compile(code)
  );
}
```

### 2. 懒加载插件
```dart
// 只在需要时加载插件模块
Future<void> loadPluginIfNeeded(String pluginId) async {
  if (_loadedPlugins.contains(pluginId)) return;
  // 加载逻辑...
  _loadedPlugins.add(pluginId);
}
```

### 3. 减少跨语言调用
```hetu
// ❌ 多次调用
fun processItems(items) {
  for (var item in items) {
    callDartMethod(item);  // 每个 item 都调用一次 Dart
  }
}

// ✅ 批量处理
fun processItems(items) {
  callDartMethodBatch(items);  // 一次性传递所有 items
}
```

---

## 📝 版本更新日志模板

建议在项目中维护一个 `HETU_CHANGELOG.md`：

```markdown
# Hetu 插件更新日志

## v3 - 2025-12-04
- 修复：移除所有 `import 'module:...'`，改为直接声明
- 修复：异步操作从 `await` 改为 `.then()`
- 修复：移除所有 `toString()` 调用
- 新增：壁纸搜索插件 `official.source.waifu`

## v2 - 2025-12-03
- 修复：HTTP 客户端绑定
- 新增：默认策略插件

## v1 - 2025-12-02
- 初始版本
```

---

## 🎓 团队协作建议

### 1. 代码审查重点
审查 Hetu 脚本时，重点检查：
- ✅ 是否有 `import 'module:...'`？
- ✅ 是否有 `await`？
- ✅ 是否有 `toString()`？
- ✅ 属性访问语法是否正确？

### 2. 新人培训材料
- 本文档 +实际错误日志
- 让新人先阅读"不要做"清单
- 结对编程第一个插件

### 3. 建立插件模板仓库
```
plugins/
  ├── template/
  │   ├── source_template.ht        # 数据源模板
  │   ├── strategy_template.ht      # 策略模板
  │   └── binding_template.dart     # 绑定模板
  └── examples/
      ├── source_waifu.ht           # 成功案例
      └── ...
```

---

## 🔗 相关资源

- [Hetu Best Practices](./hetu_best_practices.md) - 基础最佳实践
- [Walkthrough](./walkthrough.md) - 项目完成报告
- [Task](./task.md) - 任务清单
- [Implementation Plan](./implementation_plan.md) - 实施计划

---

**最后更新：** 2025-12-04  
**维护者：** Aura Wallpaper Team  
**状态：** ✅ 已验证可用
