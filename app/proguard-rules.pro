# Galaxy Pay R8 (release/AAB)
-keep class br.galaxypay.app.** { *; }
-keep class dagger.hilt.** { *; }
-keep class javax.inject.** { *; }
-dontwarn dagger.hilt.**
-dontwarn javax.inject.**
-keep class androidx.room.** { *; }
-dontwarn androidx.room.**
