# Aturan R8 tambahan untuk build release.

# Room membuat database lewat refleksi: Class.forName("<Nama>_Impl") lalu
# memanggil konstruktor tanpa argumen. Tanpa aturan ini R8 membuang
# konstruktornya, dan WorkManager (dipakai salah satu plugin) gagal dibuat
# saat aplikasi start: "Failed to create an instance of
# androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
