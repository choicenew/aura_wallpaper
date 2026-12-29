# ==============================================================================
# Aura Wallpaper & 全量微包 R8 / ProGuard 混淆保护与防裁剪规则矩阵
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. 基础配置与警告抑制 (General Optimization & Warning Suppression)
# ------------------------------------------------------------------------------
-dontwarn javax.annotation.**
-dontwarn org.jetbrains.annotations.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn java.lang.invoke.**
-dontwarn org.apache.**
-dontwarn okio.**
-dontwarn okhttp3.**
-dontwarn com.google.android.play.core.**
-dontwarn org.bouncycastle.**
-dontwarn com.nimbusds.**
-dontwarn sun.misc.Unsafe
-ignorewarnings

# 保持行号与源码属性，以便线上崩溃堆栈解析 (Keep Line Numbers & Attributes)
-keepattributes SourceFile,LineNumberTable,*Annotation*,Signature,InnerClasses,EnclosingMethod,Exceptions

# ------------------------------------------------------------------------------
# 2. Flutter 引擎核心与插件注册表保持 (Flutter Engine & Plugins)
# ------------------------------------------------------------------------------
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# ------------------------------------------------------------------------------
# 3. 宿主工程与核心微包命名空间保护 (Host App & Package Namespaces)
# ------------------------------------------------------------------------------
-keep class com.yours.aura_wallpaper.** { *; }
-keepclassmembers class com.yours.aura_wallpaper.** { *; }
-keep class com.pyromagma.** { *; }
-keepclassmembers class com.pyromagma.** { *; }
-keep class com.mypyro.** { *; }
-keepclassmembers class com.mypyro.** { *; }

# ------------------------------------------------------------------------------
# 3.1 Pigeon 跨平台强类型契约与宿主接口防裁剪 (Pigeon Generated API & Host Interfaces)
# ------------------------------------------------------------------------------
-keep class com.yours.aura_wallpaper.WallpaperHostApi** { *; }
-keep interface com.yours.aura_wallpaper.WallpaperHostApi** { *; }
-keep class com.yours.aura_wallpaper.FlutterError { *; }

# ------------------------------------------------------------------------------
# 4. JNI 原生本地方法与 C/C++ 动态链接符号保持 (JNI & Native Methods)
# ------------------------------------------------------------------------------
-keepclasseswithmembernames class * {
    native <methods>;
}

-keepclassmembers class * {
    @androidx.annotation.Keep *;
    @com.google.errorprone.annotations.Keep *;
}
-keep @androidx.annotation.Keep class * { *; }

# ------------------------------------------------------------------------------
# 5. ONNX Runtime & 移动端 AI 深度学习视觉引擎 (ONNX Runtime JNI)
# ------------------------------------------------------------------------------
-keep class ai.onnxruntime.** { *; }
-keepclassmembers class ai.onnxruntime.** { *; }
-dontwarn ai.onnxruntime.**
-keep class com.gtbluesky.onnxruntime.** { *; }
-dontwarn com.gtbluesky.onnxruntime.**

# ------------------------------------------------------------------------------
# 6. AndroidX Glance 桌面小组件与系统广播接收器 (AppWidget & Compose Glance)
# ------------------------------------------------------------------------------
-keep class androidx.glance.** { *; }
-keepclassmembers class androidx.glance.** { *; }
-dontwarn androidx.glance.**
-keep class * extends android.appwidget.AppWidgetProvider {
    public <init>();
    *;
}
-keep class * extends androidx.glance.appwidget.GlanceAppWidget {
    public <init>();
    *;
}
-keep class * extends androidx.glance.appwidget.GlanceAppWidgetReceiver {
    public <init>();
    *;
}
-keep class com.mypyro.almanac.widget.** { *; }
-keepclassmembers class com.mypyro.almanac.widget.** { *; }
-keep class com.mypyro.veherego.** { *; }
-keepclassmembers class com.mypyro.veherego.** { *; }

# ------------------------------------------------------------------------------
# 7. 数据库引擎 (Isar / SQLite / Drift)
# ------------------------------------------------------------------------------
-keep class dev.isar.** { *; }
-keep class isar.** { *; }
-keep class com.isar.** { *; }
-dontwarn dev.isar.**
-dontwarn isar.**
-keep class net.sqlcipher.** { *; }
-dontwarn net.sqlcipher.**

# ------------------------------------------------------------------------------
# 8. Google Mobile Ads (AdMob) 与商业化变现 SDK
# ------------------------------------------------------------------------------
-keep class com.google.android.gms.ads.** { *; }
-keepclassmembers class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }
-keepclassmembers class com.google.ads.** { *; }
-keep public class com.google.android.gms.ads.mediation.** { *; }
-keep public interface com.google.android.gms.ads.mediation.** { *; }
-dontwarn com.google.android.gms.ads.**
-keep class com.yours.ads_package.** { *; }
-keepclassmembers class com.yours.ads_package.** { *; }

# ------------------------------------------------------------------------------
# 9. Firebase 核心套件 (Analytics, Messaging, Remote Config, Core)
# ------------------------------------------------------------------------------
-keep class com.google.firebase.** { *; }
-keepclassmembers class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# ------------------------------------------------------------------------------
# 10. 网络引擎与 WebView (Cronet, OkHttp, InAppWebView)
# ------------------------------------------------------------------------------
-keep class org.chromium.net.** { *; }
-keepclassmembers class org.chromium.net.** { *; }
-keep class com.google.android.gms.net.** { *; }
-keepclassmembers class * extends org.chromium.net.CronetProvider {
    public <init>(android.content.Context);
}
-dontwarn org.chromium.net.**
-dontwarn com.google.android.gms.net.**
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }
-dontwarn com.pichillilorenzo.flutter_inappwebview.**
-keepattributes JavascriptInterface
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# ------------------------------------------------------------------------------
# 11. Kotlin 运行时与协程 (Kotlin Coroutines & Reflect)
# ------------------------------------------------------------------------------
-keep class kotlin.** { *; }
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlin.**
-dontwarn kotlinx.**

# ------------------------------------------------------------------------------
# 12. 序列化注解与枚举 (Serialization & Enum)
# ------------------------------------------------------------------------------
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ------------------------------------------------------------------------------
# 13. 后台保活与定时通知 (WorkManager & Local Notifications)
# ------------------------------------------------------------------------------
-keep class androidx.work.** { *; }
-keepclassmembers class androidx.work.** { *; }
-dontwarn androidx.work.**
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

