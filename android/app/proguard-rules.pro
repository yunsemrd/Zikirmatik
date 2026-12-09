-keepattributes Signature, InnerClasses, EnclosingMethod, *Annotation*

-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

-keep class com.dexterous.** { *; }

-keep class com.google.gson.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

-keep class com.baseflow.** { *; }

-keep class io.scer.pdfx.** { *; }
