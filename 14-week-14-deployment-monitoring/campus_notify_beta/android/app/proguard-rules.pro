# Pertahankan nama file dan nomor baris untuk stack trace Firebase Crashlytics
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Pertahankan class wrapper Flutter agar tidak terhapus R8
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Abaikan referensi opsional Play Core untuk deferred components yang tidak dipakai
-dontwarn com.google.android.play.core.**
