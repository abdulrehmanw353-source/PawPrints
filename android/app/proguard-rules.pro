# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# MultiDex
-keep class androidx.multidex.** { *; }

# Flutter Fire
-keep class io.flutter.plugins.firebase.** { *; }

# Model Classes (optional, but good practice)
-keep class com.example.fflutter.** { *; }
