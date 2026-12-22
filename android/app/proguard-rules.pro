# google_mobile_ads -> WorkManager -> Room: veritabanı sınıfı adıyla ve kurucusuyla açılır.
# Bu kural olmadan R8 kurucuyu siler ve yayın sürümü açılışta çöker.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
