# Aura 壁纸插件开发指南 (Aura Wallpaper Plugin Development Guide)

## 简介
Aura Wallpaper 使用 **Hetu Script (.ht)** 作为插件系统。这允许在不更新 App 的情况下动态加载新的壁纸源。
本指南定义了**标准架构**，所有插件都必须遵循该架构以确保稳定性和兼容性。

---

## 1. 文件结构与位置
*   **后缀名**: `.ht`
*   **位置**: `assets/scripts/` (内置) 或通过 UI 导入。
*   **模板**: 请参考 `assets/templates/source_plugin_template.ht` 获取启动代码。

---

## 2. 外部接口 (Externs)
**关键**: 你必须在文件顶部包含正确的 `external class` 定义。这些是脚本与原生 App 之间的桥梁。

### A. 标准 JSON 插件 (最常用)
适用于 Waifu.im, Unsplash, Pexels 等 API。
```dart
external class Webview {
  static fun fetch(url, {purgeRules, waitFor, headers, allowNavigation});
  static fun getUserAgent();
}

external class HttpClient {
  construct(options);
  fun get_req(path, {options, queryParameters});
  fun post_req(path, {data, options, queryParameters});
  fun put_req(path, {data, options, queryParameters});
  fun delete_req(path, {data, options, queryParameters});
}

external class HttpBaseOptions {
  construct({baseUrl, headers, connectTimeout, receiveTimeout});
}

external class HttpResponse {
  get statusCode;
  get statusMessage;
  get data;
  get headers;
}
```

### B. HTML 爬虫插件 (高级)
**仅当**你需要直接抓取 HTML 网页时（例如 ArtStation HTML 模式）才包含这些。
**警告**: 如果在不需要 HTML 的 JSON 插件中包含这些，可能会导致 `Runtime error: extern`。
```dart
external class Html {
  static fun parse(html);
}
external class Document {
  fun querySelector(selector);
  fun querySelectorAll(selector);
}
external class Element {
  fun attr(name);
  fun text();
  get innerHtml;
  fun querySelector(selector);
  fun querySelectorAll(selector);
}
```

---

## 3. Source 类结构
每个插件必须定义一个名为 `Source` 的类。

### 3.1 元数据字段 (Metadata)
App 识别插件所必需的字段。
```dart
class Source {
  var id = 'community.source.my_plugin'; // ID 必须全局唯一！
  var version = '1.0.0';
  var name = '我的插件';
  var author = '开发者名称';
  // ...
```

### 3.2 配置结构 `getConfigSchema()`
定义在 **设置 -> 图源设置 -> [插件名]** 中显示的选项。

| Key | Type | Description |
| :--- | :--- | :--- |
| `base_url` | text | API 接口地址。 |
| `is_nsfw` | bool | 是否允许 NSFW 内容。 |
| `api_key` | text | 用户的私有 API Key。 |
| `headers` | hidden | 自定义 Header (如 User-Agent)。 |
| `max_preload` | number | 预加载的批次数量。 |

---

## 4. 最佳实践与避坑指南 (重要)

### 4.1 使用 async/await 模式 (推荐)
现在推荐使用 `async/await` 处理异步操作。它比传统的 `.then()` 链式调用更易读且易于维护。

**✅ 正确示范:**
```dart
async fun search(query, page, {config}) {
    var res = await client.get_req(url);
    var data = res.data;
    // ... 处理数据
    return results;
}
```

**⚠️ 旧模式 (兼容):**
虽然 `.then()` 仍然有效，但建议新插件优先使用 `async/await`。

### 4.2 循环处理
Hetu 引擎在处理原生 List 的 `for-in` 循环时偶尔会出现问题。请务必使用标准的 C 风格循环。

**✅ 正确示范:**
```dart
for (var i = 0; i < list.length; i++) {
    var item = list[i];
    // 处理 item
}
```

**❌ 错误示范:**
```dart
for (var item in list) { ... } // 可能会默默失败，完全不进入循环
```

### 4.3 变量作用域
始终在 `print` 或逻辑使用变量之前声明它。

**✅ 正确示范:**
```dart
var data = res.data; 
debugPrint('Data: ' + data.toString());
```

**❌ 错误示范:**
```dart
debugPrint('Data: ' + res.data.toString()); // 直接访问深层属性打印容易出错
// 或者
debugPrint(data); // 报错: "Undefined identifier"，因为 data 还没定义
var data = res.data;
```

---

## 5. 返回数据格式
`search` 函数 **必须** 返回一个 Map 的 `List`。每个 Map 代表一张壁纸。

```dart
{
  'id': 'unique_id_123',       // 字符串
  'url': 'https://...',        // 字符串 (高清大图)
  'thumbnail': 'https://...',  // 字符串 (低清缩略图)
  'title': '标题',             // 字符串
  'author': '作者名',          // 字符串
  'authorAvatar': 'https://',  // 字符串 (可选)
  'tags': ['anime', 'blue']    // 字符串列表 List<String>
}
```

---

## 6. 常见故障排除 (Troubleshooting)

| 错误信息 | 原因 | 解决方法 |
| :--- | :--- | :--- |
| `Runtime error: [module] ...` | 调用了未定义的模块或路径错误。 | 检查 `module` 参数（原 `moduleName` 已废弃）。 |
| `Runtime error: extern ... Null check operator` | 你定义了 `external class` (如 `Html`) 但 App 没有绑定它。 | 如果你是纯 JSON 插件，请删除顶部的 `Html`/`Document` extern 定义。 |
| `Undefined identifier [data]` | 你在使用变量之前就尝试打印 (debugPrint) 它。 | 调整代码顺序，把 `var data = ...` 移到使用它的行**上面**。 |
| `Returning 0 results` (但显示找到 X 张) | 循环逻辑坏了。 | 改用 `for (var i=0; i<len; i++)` 循环。 |
| `IOError` / `Network Error` | API 被墙或 URL 错误。 | 检查 `base_url` 和 `headers` 中的 User-Agent。 |
