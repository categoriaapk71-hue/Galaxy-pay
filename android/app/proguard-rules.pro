# R8/ProGuard Galaxy Pay: minify + shrink ligados no release.
# Flutter e plugins precisam manter entry points; o resto é
# renomeado/removido. Nenhum segredo mora no APK, então ofuscação
# aqui é só dificultar leitura, nunca esconder chave.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# R8 full mode: embedding do Flutter referencia classes opcionais
# (androidx.lifecycle/window, Play Core) que nem sempre estao no
# classpath. Sem isto o minify falha com "Missing class".
-keep class androidx.lifecycle.** { *; }
-keep class androidx.window.** { *; }
-dontwarn androidx.**
-dontwarn com.google.android.play.**
-dontwarn kotlin.**
-dontwarn org.jetbrains.**
-dontwarn javax.**
-dontwarn java.**

# Classes opcionais referenciadas pelo embedding (Play Core,
# conscrypt, sun.misc etc.) nao podem derrubar o minify.
-dontwarn **
