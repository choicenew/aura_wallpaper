# Aura Wallpaper Plugin Development Guide

## Introduction
Aura Wallpaper uses **Hetu Script (.ht)** for its plugin system. This allows dynamic loading of wallpaper sources without app updates.
This guide defines the **Standard Architecture** that all plugins must follow to ensure stability and compatibility.

---

## 1. File Structure & location
*   **Extension**: `.ht`
*   **Location**: `assets/scripts/` (Built-in) or imported via UI.
*   **Template**: Refer to `assets/templates/source_plugin_template.ht` for the starter code.

---

## 2. External Interfaces (Externs)
**CRITICAL**: You must include the correct `external class` definitions at the top of your file. These bridge the script to the App's native code.

### A. Standard JSON Plugins (Most Common)
Use these for APIs like Waifu.im, Unsplash, Pexels.
```dart
external class Webview {
  static fun fetch(url, {purgeRules, waitFor, headers, allowNavigation});
  static fun getUserAgent();
}

external class HttpClient {
  construct(options);
  fun get_req(path, {options, queryParameters});
}

external class HttpBaseOptions {
  construct({baseUrl, headers});
}

external class HttpResponse {
  get statusCode;
  get data;
}
```

### B. HTML Scraping Plugins (Advanced)
**ONLY** include these if you are scraping raw HTML (e.g. ArtStation HTML mode).
**WARNING**: Including these in a JSON plugin without proper binding support may cause `Runtime error: extern`.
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

## 3. The `Source` Class
Every plugin must define a class named `Source`.

### 3.1 Metadata Fields
Required for the app to recognize the plugin.
```dart
class Source {
  var id = 'community.source.my_plugin'; // Must be unique!
  var version = '1.0.0';
  var name = 'My Plugin';
  var author = 'My Name';
  // ...
```

### 3.2 `getConfigSchema()`
Defines the settings available in **Settings -> Sources -> [Plugin Name]**.

| Key | Type | Description |
| :--- | :--- | :--- |
| `base_url` | text | The API Endpoint. |
| `is_nsfw` | bool | Toggle for NSFW content. |
| `api_key` | text | User's private API key. |
| `headers` | hidden | Custom headers (User-Agent, etc). |
| `max_preload` | number | How many batches to buffer. |

---

## 4. Best Practices & Patterns (VITAL)

### 4.1 Using async/await Patterns (Recommended)
It is now recommended to use the `async/await` pattern for handling asynchronous operations. It provides better readability and maintainability compared to `.then()` chains.

**✅ DO:**
```dart
async fun search(query, page, {config}) {
    var res = await client.get_req(url);
    var data = res.data;
    // ... process data
    return results;
}
```

**⚠️ LEGACY (Compatible):**
While `.then()` callback patterns still work, new plugins should prioritize `async/await`.

### 4.2 Handling Loops
The Hetu engine sometimes struggles with `for-in` on native List objects. Use a standard C-style loop to be safe.

**✅ DO:**
```dart
for (var i = 0; i < list.length; i++) {
    var item = list[i];
    // process item
}
```

**❌ AVOID:**
```dart
for (var item in list) { ... } // May silently fail or not iterate
```

### 4.3 Variable Scope
Always define variables before using them in `print` or logic.

**✅ DO:**
```dart
var data = res.data; 
debugPrint('Data: ' + data.toString());
```

**❌ AVOID:**
```dart
debugPrint('Data: ' + res.data.toString()); // Accessing property inside specific print calls can sometimes fail
// OR
debugPrint(data); // "Undefined identifier" if 'data' wasn't declared yet
var data = res.data;
```

---

## 5. Return Data Format
The `search` function **MUST** return a `List` of Maps. Each Map represents one wallpaper.

```dart
{
  'id': 'unique_id_123',       // String
  'url': 'https://...',        // String (High Res)
  'thumbnail': 'https://...',  // String (Low Res)
  'title': 'My Wallpaper',     // String
  'author': 'Artist Name',     // String
  'authorAvatar': 'https://',  // String (Optional)
  'tags': ['anime', 'blue']    // List<String>
}
```

---

## 6. Troubleshooting

| Error | Cause | Fix |
| :--- | :--- | :--- |
| `Runtime error: extern ... Null check operator` | You defined an `external class` (like `Html`) but the app didn't bind it. | Remove unused `external class` definitions (e.g. `Html`) if you are writing a standard JSON plugin. |
| `Undefined identifier [data]` | You tried to use (debugPrint) a variable before declaring it. | Move `var data = ...` **above** the line where you use `data`. |
| `Returning 0 results` (but found X) | Your loop logic is broken. | Switch to `for (var i=0; i<len; i++)` loop. |
| `IOError` / `Network Error` | API block or bad URL. | Check `base_url` and `headers` (User-Agent). |
