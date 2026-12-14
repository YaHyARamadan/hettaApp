# Flutter and its plugins ship their own consumer rules.
-keep class io.flutter.** { *; }

# Flutter references Play Core for deferred components, which this app does not use.
-dontwarn com.google.android.play.core.**

# shared_preferences_android and path_provider_android call their Kotlin
# classes from Dart through JNI (package:jni), by name. Keep the plugins whole
# so R8 can never rename or drop what Dart looks up at run time.
-keep class io.flutter.plugins.** { *; }
-keep class androidx.datastore.** { *; }

# flutter_local_notifications stores its notifications with Gson; R8 must
# keep the generic signatures or release builds crash when one is shown.
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.dexterous.** { *; }
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
