# EcoTour Admin ProGuard / R8 Rules
# Bao ve cac model Gson, Retrofit va bieu do khi bat minify o ban Release

-keep class com.nhomnoname.ecotouradmin.models.** { *; }
-keepattributes Signature, *Annotation*

# Gson
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# Retrofit / OkHttp
-keepattributes RuntimeVisibleAnnotations, RuntimeVisibleParameterAnnotations
-keepclassmembers,allowshrinking,allowobfuscation interface * {
    @retrofit2.http.* <methods>;
}
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn retrofit2.**

# MPAndroidChart
-keep class com.github.mikephil.charting.** { *; }
