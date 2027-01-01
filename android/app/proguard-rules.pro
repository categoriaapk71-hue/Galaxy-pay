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
