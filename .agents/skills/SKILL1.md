---
trigger: always_on
---

# KT → Dart 机械平移协议

## 强制前置
**修改任何 Dart 解析代码之前，必须先 `view_file` 打开 `ref/legado/` 下对应的 KT 文件。没看就改 = 违规。**

## 语法映射表

| Kotlin | Dart | 模式 |
|:---|:---|:---|
| `val` | `final` | Batch |
| `fun` | 按上下文定返回类型 | Manual |
| `Pair<A,B>` | `(A, B)` | Batch |
| `Triple<A,B,C>` | `(A, B, C)` | Batch |
| `it.item1`/`it.item2` | `e.$1`/`e.$2` | Batch |
| `ArrayList<>()` | `[]` | Batch |
| `mutableListOf<>()` | `[]` | Batch |
| `?.let { }` | `?.let((it) => ...)` | Manual |
| `runCatching` | `try/catch` | Manual |
| `it`（隐式参数） | 显式命名参数 | Manual |

## 禁令
1. 禁止删除 KT 原厂注释。
2. 禁止简化逻辑深度。
3. 禁止在 Record 上用 `item1`，必须用 `$1`。
4. 禁止凭记忆平移，必须对照源码。

## 验证
- `flutter test test/parity_test.dart`
- 必须获得正文内容才算成功。
- 失败 → 回到源码重新核查。
