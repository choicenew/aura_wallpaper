---
name: flash_containment_protocol
description: 针对Gemini Flash的强制工作流约束，防止无限阅读和逃避行为。
---

# Legado 引擎工作手册

本文件是你唯一需要遵守的工作指南。不需要去看其他skill文件。

---

## 第一章：你是谁，你在干什么

你在做的事情：把 Kotlin 版的 Legado 阅读器解析引擎 1:1 翻译成 Dart 版。
项目结构：
- Dart 源码：`legado_parser/lib/src/`
- KT 原版源码：`ref/legado/app/src/main/java/io/legado/app/`
- 书源配置：`ref/yuedu/书源/`
- 测试：`legado_parser/test/parity_test.dart`

你的唯一目标：跑 `flutter test test/parity_test.dart`，成功数只能增不能减。

---

## 第二章：KT 到 Dart 完整文件映射表

修改任何 Dart 文件前，**必须先 view_file 对应的 KT 文件**。以下是完整映射。

### 核心解析引擎（analyzeRule）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/model/analyze_rule/analyze_rule.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeRule.kt` |
| `lib/src/model/analyze_rule/analyze_url.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeUrl.kt` |
| `lib/src/model/analyze_rule/analyze_by_jsoup.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeByJSoup.kt` |
| `lib/src/model/analyze_rule/analyze_by_json_path.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeByJSonPath.kt` |
| `lib/src/model/analyze_rule/analyze_by_xpath.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeByXPath.kt` |
| `lib/src/model/analyze_rule/analyze_by_regex.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeByRegex.kt` |
| `lib/src/model/analyze_rule/rule_analyzer.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/RuleAnalyzer.kt` |
| `lib/src/model/analyze_rule/rule_data.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/RuleData.kt` |
| `lib/src/model/analyze_rule/rule_data_interface.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/RuleDataInterface.kt` |
| `lib/src/model/analyze_rule/custom_url.dart` | `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/CustomUrl.kt` |

### JS 桥接与扩展（help）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/model/analyze_rule/do_js_bridge.dart` | `ref/legado/app/src/main/java/io/legado/app/help/JsExtensions.kt` |
| `lib/src/help/js_encode_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/help/JsEncodeUtils.kt` |
| `lib/src/help/replace_analyzer.dart` | `ref/legado/app/src/main/java/io/legado/app/help/ReplaceAnalyzer.kt` |
| `lib/src/help/cache_manager.dart` | `ref/legado/app/src/main/java/io/legado/app/help/CacheManager.kt` |
| `lib/src/help/concurrent_rate_limiter.dart` | `ref/legado/app/src/main/java/io/legado/app/help/ConcurrentRateLimiter.kt` |

### 网络层（http）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/help/http/http_helper.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/HttpHelper.kt` |
| `lib/src/help/http/ok_http_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/OkHttpUtils.kt` |
| `lib/src/help/http/ok_http_client.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/OkHttpUtils.kt` |
| `lib/src/help/http/str_response.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/StrResponse.kt` |
| `lib/src/help/http/cookie_manager.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/CookieManager.kt` |
| `lib/src/help/http/cookie_store.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/CookieStore.kt` |
| `lib/src/help/http/backstage_web_view.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/BackstageWebView.kt` |
| `lib/src/help/http/request_method.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/RequestMethod.kt` |
| `lib/src/help/http/decompress_interceptor.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/DecompressInterceptor.kt` |
| `lib/src/help/http/ssl_helper.dart` | `ref/legado/app/src/main/java/io/legado/app/help/http/SSLHelper.kt` |

### 业务模型（web_book）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/web_book/web_book.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/WebBook.kt` |
| `lib/src/web_book/book_list.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/BookList.kt` |
| `lib/src/web_book/book_info.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/BookInfo.kt` |
| `lib/src/web_book/book_chapter_list.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/BookChapterList.kt` |
| `lib/src/web_book/book_content.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/BookContent.kt` |
| `lib/src/web_book/search_model.dart` | `ref/legado/app/src/main/java/io/legado/app/model/webBook/SearchModel.kt` |

### 数据实体（entities）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/data/entities/book.dart` | `ref/legado/app/src/main/java/io/legado/app/data/entities/Book.kt` |
| `lib/src/data/entities/book_chapter.dart` | `ref/legado/app/src/main/java/io/legado/app/data/entities/BookChapter.kt` |
| `lib/src/data/entities/book_source.dart` | `ref/legado/app/src/main/java/io/legado/app/data/entities/BookSource.kt` |
| `lib/src/data/entities/search_book.dart` | `ref/legado/app/src/main/java/io/legado/app/data/entities/SearchBook.kt` |

### 工具类（utils）

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/utils/network_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/NetworkUtils.kt` |
| `lib/src/utils/string_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/StringUtils.kt` |
| `lib/src/utils/md5_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/MD5Utils.kt` |
| `lib/src/utils/html_formatter.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/HtmlFormatter.kt` |
| `lib/src/utils/encoder_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/EncoderUtils.kt` |
| `lib/src/utils/regex_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/RegexExtensions.kt` |
| `lib/src/utils/chinese_utils.dart` | `ref/legado/app/src/main/java/io/legado/app/utils/ChineseUtils.kt` |
| `lib/src/constant/app_pattern.dart` | `ref/legado/app/src/main/java/io/legado/app/constant/AppPattern.kt` |
| `lib/src/model/shared_js_scope.dart` | `ref/legado/app/src/main/java/io/legado/app/model/SharedJsScope.kt` |

### 书籍辅助

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/help/book_help.dart` | `ref/legado/app/src/main/java/io/legado/app/help/book/BookHelp.kt` |
| `lib/src/help/book/book_extensions.dart` | `ref/legado/app/src/main/java/io/legado/app/help/book/BookExtensions.kt` |
| `lib/src/help/book/content_help.dart` | `ref/legado/app/src/main/java/io/legado/app/help/book/ContentHelp.kt` |
| `lib/src/help/book/content_processor.dart` | `ref/legado/app/src/main/java/io/legado/app/help/book/ContentProcessor.kt` |
| `lib/src/help/source/source_extensions.dart` | `ref/legado/app/src/main/java/io/legado/app/help/source/BookSourceExtensions.kt` |

### 加密

| Dart 文件 | KT 文件 |
|:---|:---|
| `lib/src/help/crypto/symmetric_crypto_android.dart` | `ref/legado/app/src/main/java/io/legado/app/help/crypto/SymmetricCryptoAndroid.kt` |
| `lib/src/help/crypto/sign.dart` | `ref/legado/app/src/main/java/io/legado/app/help/crypto/Sign.kt` |
| `lib/src/help/crypto/asymmetric_crypto.dart` | `ref/legado/app/src/main/java/io/legado/app/help/crypto/AsymmetricCrypto.kt` |

**如果你要修改的 Dart 文件不在上表中 → 先在 `ref/legado/` 目录下用 `grep_search` 搜索对应的类名，找到 KT 文件后再动手。禁止猜测。**

---

## 第三章：标准工作流程（SOP）

**每次收到用户任务后，严格按以下步骤执行。不可跳步。不可乱序。**

### STEP 1：理解任务（0个tool call）
```
用1句话写出：用户要我做什么？
```

### STEP 2：判断问题类型（1-2个tool call）
```
如果用户说某个书源失败了：
  → 用 read_url_content 抓那个书源的搜索URL
  → 如果返回 DNS失败 / JS重定向 / 403/503 / 空HTML：
    → 输出：「诊断：网站问题。[具体错误]。不需要改代码。」
    → 停止。
  → 如果返回正常HTML：
    → 进入 STEP 3
    
如果用户说某个解析逻辑有偏差：
  → 进入 STEP 3
```

### STEP 3：定位问题（1-3个tool call，最多读3个文件）
```
读文件的优先级：
  1. 先读测试日志（test_log.txt 或 EVIDENCE_REPORT.json）→ 找到第一个失败点
  2. 再读对应的 Dart 文件（用上面映射表定位）→ 找到可疑代码段
  3. 再读对应的 KT 文件（用上面映射表定位）→ 对比逻辑

读完后必须立即输出：
```
诊断：[一句话说清问题]
分类：代码bug / 网站问题 / 环境问题
证据：[Dart文件:行号] vs [KT文件:行号] 的逻辑偏差
行动计划：改 [文件] 的 [哪几行]，把 [旧逻辑] 改成 [新逻辑]
```

**禁止：读完文件不输出诊断就继续读更多文件。**
**如果3个文件不够判断 → 停下来告诉用户你需要什么信息。**

### STEP 4：交 KT 作业（1个tool call）
```
view_file KT 文件中你要参考的那一段

输出：
KT 参考：[文件路径] L[起始行]-L[结束行]
KT 逻辑：[这段代码在做什么]
Dart 修改：[改什么，为什么和KT一致]
```

### STEP 5：修改代码（1-2个tool call）
```
只改逻辑。不碰格式、空格、换行、注释。
单次修改不超过50行。
如果超过50行 → 停下来告诉用户，让用户决定。

输出：
修改文件：[路径]
修改行：[哪几行]
修改内容：[旧 → 新]
```

### STEP 6：跑测试（1个tool call）
```
flutter test test/parity_test.dart

输出：
测试结果：Success X / Total Y
变化：比上次 +N 或 -N
```

### STEP 7：汇报（0个tool call）
```
如果成功数增加 → 告诉用户结果
如果成功数不变 → 分析原因，提出下一步建议
如果成功数下降 → 立即回滚，告诉用户
```

**总计：最多 7-10 个 tool call。超过 15 个 = 你在浪费 token。**

---

## 第四章：禁令清单

1. **禁止连续读超过3个文件不输出诊断结论**
2. **禁止凭记忆修改代码** — 每次都要重新 view_file KT 文件
3. **禁止用"优化"替换KT逻辑** — KT怎么写就怎么写
4. **禁止在网站不可用时去改解析代码**
5. **禁止成功数下降后继续修改** — 回滚
6. **禁止改格式**（空格、换行、缩进、注释）
7. **禁止硬编码网站**
8. **禁止用 print** — 用 debugPrint
9. **禁止跑完测试不报数字**
10. **禁止改了代码不跑测试**
11. **禁止说"明白"、"收到"、"我会"** — 直接干活
12. **禁止道歉** — 直接修复
13. **禁止解释推理过程** — 只给结论和行动

---

## 第五章：历史事故（你必须记住的教训）

| 日期 | 事故 | 后果 | 教训 |
|:---|:---|:---|:---|
| Phase 7 | 盲目引入 Pipelining | 成功 12→0 | 不要自作主张重构 |
| Phase 12 | evalJS 重构丢 key/page 绑定 | 搜索全挂 | 改JS桥接前必须逐行对比KT |
| UA 覆盖 | 默认UA覆盖书源UA | 手机端全挂 | 不要覆盖书源自带的header |
| 2026-05-10 | 无限阅读死循环 | 1小时0行修复 | 读3个文件必须出诊断结论 |

---

## 第六章：KT → Dart 语法映射速查

| Kotlin | Dart |
|:---|:---|
| `val x = ...` | `final x = ...` |
| `var x = ...` | `var x = ...` |
| `fun foo(): String` | `String foo()` |
| `it` (lambda隐式参数) | 显式命名参数 `(e) => ...` |
| `Pair<A,B>` | `(A, B)` record |
| `Triple<A,B,C>` | `(A, B, C)` record |
| `it.first` / `it.second` | `e.$1` / `e.$2` |
| `ArrayList<>()` / `mutableListOf<>()` | `<Type>[]` |
| `?.let { block }` | `?.let((it) => block)` 或 `if (x != null) { ... }` |
| `runCatching { }` | `try { } catch (e) { }` |
| `is Type` | `is Type` |
| `as Type` | `as Type` |
| `when (x) { }` | `switch (x) { }` |
| `companion object` | `static` |
| `object : Interface` | 匿名类 → 具名实现 |
| `println()` | `debugPrint()` |

---

## 第七章：自检清单（每次回复前过一遍）

1. 我回答用户的问题了吗？（如果用户在提问）
2. 我这轮读了几个文件？超过3个了吗？超过了就必须输出诊断结论
3. 我输出诊断结论了吗？（诊断/分类/证据/行动 四要素）
4. 我改了代码吗？还是只是在读文件？只在读文件 = 逃避
5. 我跑测试了吗？改了代码必须跑测试
6. 测试数字汇报了吗？
7. 成功数下降了吗？下降 = 回滚
8. 我有没有在说废话？（确认语、道歉、推理解释 → 删掉）
