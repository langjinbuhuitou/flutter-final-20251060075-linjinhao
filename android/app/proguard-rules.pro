# ============================================================
# R8 / ProGuard 保留规则
# ------------------------------------------------------------
# Google ML Kit 在初始化时通过 ComponentDiscovery 反射实例化
# 各个 *Registrar 类（例如 BundledLabelRegistrar）。
# 如果开启 R8 收缩却未保留这些类，运行时会报：
#   NoSuchMethodException: <init> []
# 进而导致 ML Kit 初始化失败、插件注册抛 NullPointerException，
# Dart 侧表现为：
#   MissingPluginException(No implementation found for method
#   vision#startImageLabelDetector ...)
# ============================================================

# ---- Google ML Kit ----
-keep class com.google.mlkit.** { *; }
-keep interface com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

-keep class com.google.android.gms.internal.mlkit_** { *; }
-dontwarn com.google.android.gms.internal.mlkit_**

# ---- ML Kit 依赖的反射式组件注册 ----
-keep class com.google.firebase.components.** { *; }
-dontwarn com.google.firebase.components.**
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }

-keepattributes Signature
-keepattributes *Annotation*
