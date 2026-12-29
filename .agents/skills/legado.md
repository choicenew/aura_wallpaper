---
trigger: always_on
---

# Legado 解析引擎铁律

## 1. KT 源码审查前置 [最高技术优先级]
**在修改任何 Dart 解析代码之前，必须先打开并阅读 `ref/legado/` 目录下对应的 KT 原文件。**
- 没看 KT 就改 Dart = 废物行为
- **KT 文件路径映射表**（禁止猜路径）：
  - `analyze_rule.dart` → `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeRule.kt`
  - `analyze_url.dart` → `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeUrl.kt`
  - `analyze_by_jsoup.dart` → `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/AnalyzeByJSoup.kt`
  - `rule_analyzer.dart` → `ref/legado/app/src/main/java/io/legado/app/model/analyzeRule/RuleAnalyzer.kt`
  - `do_js_bridge.dart` → `ref/legado/app/src/main/java/io/legado/app/help/JsExtensions.kt`
- 禁止凭记忆修改。禁止凭猜测修改。必须物理打开 KT 文件对照后才能动手

## 2. 100% Parity
1. 逻辑必须 1:1 还原 KT 版本
2. 禁止简化逻辑深度
3. 禁止用"优化"覆盖原版逻辑
4. 保留原厂注释
5. 保持变量名对齐

## 3. 通用引擎
1. 纯 package，禁止引入 UI
2. 禁止硬编码任何网站
3. 所有修复必须应用在通用解析层（AnalyzeRule、RuleAnalyzer 等）
4. 404/503/Cloudflare/DNS失败/JS重定向 是网络问题，不需要修改解析逻辑

## 4. 修改纪律
1. 一次修一个逻辑问题
2. 修完跑全量测试
3. 成功数只能增不能减，减了就回滚
4. 重大改动 → 立即停止汇报
5. 禁止暗箱操作

## 5. 调试SOP
当测试失败时：
1. **先验证网站**：用 read_url_content 抓URL → DNS失败/JS重定向/403 → 网站问题 → 不改代码
2. **再定位断点**：从日志中找第一个 Count: 0 → 提取 Rule 和 HTML
3. **再对比KT**：view_file KT文件 → 逐行对比
4. **最后修复**：只改偏差点 → 跑测试 → 汇报数字