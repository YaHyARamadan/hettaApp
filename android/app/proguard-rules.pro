# Flutter and its plugins ship their own consumer rules.
-keep class io.flutter.** { *; }

# Flutter references Play Core for deferred components, which this app does not use.
-dontwarn com.google.android.play.core.**
