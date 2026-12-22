# Google Play yayın rehberi

Baştan sona sırayla ilerle. Şartlar 22 Aralık 2026'da Google'ın yardım sayfalarından kontrol edildi; Play Console'daki menü adları zamanla değişebilir.

**Süre planı:** Kimlik doğrulaması, en az 14 günlük kapalı test ve genellikle 7 güne kadar süren üretim incelemesi var. Yayın aynı gün olmaz.

## 1. Geliştirici hesabı aç

1. https://play.google.com/console adresinde Google hesabınla kaydol. 18 yaşını doldurmuş olman gerekir.
2. Hesap türünü seç. Şirketin yoksa **Kişisel**. Tür sonradan değiştirilemez.
3. Bir defalık 25 ABD doları kayıt ücretini banka veya kredi kartıyla öde. Ön ödemeli kart kabul edilmez.
4. Yasal adın ve adresinle kimliğini doğrula. Bilgiler kimliğinle aynı olmalı, yanlış bilgide ücret iade edilmez.
5. Play Console mobil uygulamasıyla gerçek bir Android telefona erişimini doğrula.
6. Hesap ayrıntılarında hangi bilgilerinin Play'de herkese görüneceğini kontrol et.

Google hesabında iki adımlı doğrulamayı aç.

## 2. İmza anahtarını oluştur ve yedekle

Bu komut bir kez çalıştırılır. PowerShell'de proje klasöründeyken:

```powershell
keytool -genkeypair -v -storetype PKCS12 -keystore android\serit-yukleme.jks -keyalg RSA -keysize 2048 -validity 10000 -alias serit
```

`keytool` bulunamazsa Android Studio'nun `jbr\bin` klasöründeki `keytool.exe` dosyasını tam yoluyla çalıştır.

Sonra `android/key.properties` dosyasını oluştur:

```properties
storeFile=serit-yukleme.jks
storePassword=PAROLAN
keyAlias=serit
keyPassword=PAROLAN
admobAppId=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY
```

- `storeFile`, `android` klasörüne göre yazılır.
- PKCS12 anahtarında iki parola aynıdır.
- `admobAppId` değerini 3. adımda alacaksın. O zamana kadar satırı hiç yazma; test kimliği kullanılır.
- `.jks` ve `key.properties` git'e eklenmez. Kimseyle paylaşma.

**Yedek:** `.jks` dosyasını ve parolayı bilgisayarın dışında iki ayrı yerde sakla (örneğin parola yöneticisi ve USB bellek). Bu anahtar *yükleme anahtarıdır*. Play App Signing kullanıldığında kullanıcılara giden asıl anahtar Google'da durur. Yükleme anahtarını kaybedersen Play Console > Play uygulama imzalama sayfasından sıfırlama isteyebilirsin, ama güncelleme yayınlaman gecikir.

## 3. AdMob'u hazırla

1. https://admob.google.com adresinde hesap aç, ödeme bilgilerini gir. Hesap doğrulaması genellikle 24 saate kadar, nadiren 2 haftaya kadar sürer.
2. **Uygulamalar > Uygulama ekle**: Android seç, mağazada henüz yok de, ad olarak `Şerit` yaz.
3. Üç reklam birimi oluştur: banner, geçiş reklamı ve ödüllü reklam.

AdMob iki tür kimlik verir. Uygulama kimliğinde `~`, reklam birimi kimliğinde `/` bulunur.

| AdMob'daki kimlik | Nereye yazılır |
| --- | --- |
| Uygulama kimliği (`~`) | `android/key.properties` içinde `admobAppId` |
| Banner birimi (`/`) | `ADMOB_BANNER` |
| Geçiş reklamı birimi (`/`) | `ADMOB_INTERSTITIAL` |
| Ödüllü reklam birimi (`/`) | `ADMOB_REWARDED` |

Reklam birimleri derlemede verilir, `lib/core/ads_mobile.dart` okur. Proje kökünde `reklam.json` oluştur (git'e eklenmez):

```json
{
  "ADMOB_BANNER": "ca-app-pub-XXXXXXXXXXXXXXXX/1111111111",
  "ADMOB_INTERSTITIAL": "ca-app-pub-XXXXXXXXXXXXXXXX/2222222222",
  "ADMOB_REWARDED": "ca-app-pub-XXXXXXXXXXXXXXXX/3333333333"
}
```

Kimlik verilmezse ve hata ayıklama sürümlerinde Google'ın test reklamları çıkar. **Gerçek reklamlarına kendin tıklama, başkalarından da tıklamasını isteme.** AdMob hesabın kapatılabilir. Test telefonlarını AdMob > Ayarlar > Test cihazları bölümüne ekle.

### Reklam izni mesajı (UMP)

AdMob > **Gizlilik ve mesajlaşma** > Avrupa düzenlemeleri:

1. Mesaj oluştur, Şerit'i seç, dili Türkçe yap.
2. "İzin verme" seçeneğini aç.
3. Hedef olarak AEA, Birleşik Krallık ve İsviçre'yi ya da her yeri seç. Uygulamayı yalnızca Türkiye'de yayınlasan bile mesajı oluştur.
4. Gizlilik politikası adresini gir ve **Yayınla**. Taslak yeterli değildir.

Uygulama mesajı tanıtım ekranından sonra kendiliğinden sorar. Mesaj ayarı eksikse izin bilgisi alınamayabilir ve reklam hiç yüklenmeyebilir. Türkiye'deki kullanıcılar için hangi iznin gerektiğinden emin değilsen KVKK konusunda bir uzmana danış.

## 4. app-ads.txt dosyasını yayınla

AdMob bu dosyayı mağazadaki geliştirici web sitesinin **kök dizininde** arar. `https://berkayduzgun.github.io/serit/app-ads.txt` işe yaramaz.

1. GitHub'da `BerkayDuzgun.github.io` adında herkese açık ayrı bir depo aç.
2. İçine `app-ads.txt` dosyası ekle. Satırı AdMob > Uygulamalar > app-ads.txt bölümünden kopyala. Şuna benzer:

   ```
   google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0
   ```

3. Aynı depoya kısa bir `index.html` koy ve Settings > Pages bölümünden yayını aç.
4. `https://berkayduzgun.github.io/app-ads.txt` adresini tarayıcıda açıp satırı gör.
5. Play mağaza girişindeki web sitesi alanına `https://berkayduzgun.github.io` yaz.

Uygulama yayınlandıktan sonra en az 24 saat bekleyip AdMob'da **Güncellemeleri kontrol et** düğmesine bas.

## 5. AAB dosyasını derle

Her yüklemede `pubspec.yaml` içindeki `version` satırında `+` işaretinden sonraki sayıyı artır: `1.0.0+1`, sonra `1.0.1+2`.

```powershell
flutter test
flutter build appbundle --release --dart-define-from-file=reklam.json
```

Kimlikleri tek tek vermek istersen:

```powershell
flutter build appbundle --release --dart-define=ADMOB_BANNER=KIMLIK --dart-define=ADMOB_INTERSTITIAL=KIMLIK --dart-define=ADMOB_REWARDED=KIMLIK
```

Dosya: `build/app/outputs/bundle/release/app-release.aab`

Yüklemeden önce kontrol et:

- `key.properties` içinde `storeFile` satırı var. Yoksa paket hata ayıklama anahtarıyla imzalanır ve Play reddeder.
- `admobAppId` ile üç reklam birimi aynı AdMob uygulamasına ait. Birini unutursan o alan uyarı vermeden test kimliğiyle derlenir.
- Hedef API düzeyi 36 veya üstü. 31 Ağustos 2026'dan beri yeni uygulamalarda şart. Projedeki Flutter sürümünün varsayılanı 36.

## 6. Uygulamayı Play Console'da oluştur

1. **Uygulama oluştur**: ad `Şerit: Ehliyet Sınavı`, paket adı `com.berkayduzgun.serit`, dil Türkçe, tür Uygulama, Ücretsiz. Paket adı sonradan değiştirilemez.
2. Play App Signing şartlarını kabul et.
3. Metin ve görselleri [magaza.md](magaza.md) dosyasından gir.
4. **Uygulama içeriği** bölümündeki formları aşağıdaki gibi doldur.

### Form cevapları

| Form | Cevap |
| --- | --- |
| Gizlilik politikası | `https://github.com/BerkayDuzgun/serit/blob/main/PRIVACY.md` (depo herkese açık olmalı) |
| Reklamlar | **Evet, uygulamamda reklam var** |
| Uygulama erişimi | Bütün işlevler özel erişim olmadan kullanılabilir; giriş yok |
| Reklam kimliği | **Evet**, kullanım amacı: reklamcılık, analiz, dolandırıcılığı önleme. AdMob SDK'sı gerekli izni kendisi ekler. |
| Devlet uygulamaları | Resmî kurum adına geliştirilmedi. Kaynak bağlantıları ve bağımsızlık notu mağaza açıklamasında kalmalı. |
| Finansal özellikler | Yok |
| Sağlık | Uygulama sağlık hizmeti vermez, sağlık verisi toplamaz. İlk yardım yalnızca sınav dersi olarak var. Seçenekleri okuyup buna uyanı işaretle. |
| Haber uygulaması | Hayır |

### Hedef kitle

Önerilen seçim yalnızca **18 yaş ve üzeri**.

Bazı ehliyet sınıfları 16 yaşında alınabildiği için **16-17** grubunu da seçebilirsin. Ancak Google bu grubun bazı ülkelerde çocuk sayılabileceğini ve o durumda Aile Politikası şartlarının uygulanacağını belirtiyor. 15 yaş ve altındaki hiçbir grubu seçme. Uygulama çocuklara yönelik değildir. "Mağaza girişi istemeden çocukların ilgisini çekebilir mi?" sorusu çıkarsa cevap **Hayır**.

"Küçüklerin erişimini kısıtla" kutusunu işaretleme. İşaretlersen Google'ın 18 yaşından küçük saydığı kullanıcılar uygulamayı bulamaz.

### İçerik derecelendirme

Anketi e-posta adresinle başlat ve oyun dışındaki uygulama kategorisini seç. Şiddet, cinsellik, küfür, uyuşturucu özendirme, kumar, kullanıcılar arası iletişim, konum paylaşımı ve dijital satın alma sorularının cevabı **Hayır**. İlk yardım sorularında yaralanmalar yalnızca eğitim amacıyla ve yazıyla geçer. Sorulursa böyle belirt.

### Veri güvenliği

Google'ın tanımında cihazdan çıkmayan veri "toplanmış" sayılmaz. Cevaplar, sonuçlar, bildirim ayarı ve kullanıcının elle aldığı yedek geliştiriciye gönderilmediği için forma yazılmaz. AdMob'un gönderdiği veriler yazılır.

| Soru | Cevap |
| --- | --- |
| Uygulama kullanıcı verisi topluyor veya paylaşıyor mu? | Evet |
| Veriler aktarım sırasında şifreleniyor mu? | Evet |
| Hesap oluşturma var mı? | Hayır |
| Veri silme isteği yolu sunuyor musun? | Hayır. Çalışma verisi sende değil; kullanıcı onu Ayarlar'dan siler. AdMob verisi için ayrı bir silme yolu sunulmuyor. |

Aşağıdaki türlerin hepsi için **toplanıyor** ve **paylaşılıyor**, geçici işleme **hayır**, toplama **zorunlu**, amaç **reklamcılık veya pazarlama, analiz, dolandırıcılığı önleme** seç:

| Veri türü | Neden |
| --- | --- |
| Yaklaşık konum | AdMob IP adresinden genel konum çıkarabilir |
| Uygulama etkileşimleri | Açılış, dokunma ve reklam izleme bilgisi |
| Kilitlenme günlükleri | Reklam SDK'sının tanı verisi |
| Teşhis | Açılış süresi, takılma ve enerji kullanımı |
| Cihaz veya diğer kimlikler | Reklam kimliği ve uygulama grubu kimliği |

Reklam SDK'sı güncellenince [Google'ın güncel listesini](https://developers.google.com/admob/android/privacy/play-data-disclosure) kontrol et. Yeni bir SDK eklersen bu formu ve `PRIVACY.md` dosyasını da güncelle.

## 7. Kapalı test

13 Kasım 2023'ten sonra açılan **kişisel** hesaplarda üretime başvurmadan önce şunlar gerekir:

- Kapalı teste katılmış en az **12 test kullanıcısı**
- Bu kullanıcıların en az **14 gün boyunca kesintisiz** katılımcı kalması

Adımlar:

1. İstersen önce **Dahili test** ile kendi telefonunda dene. Dahili test 12 kişi şartına sayılmaz.
2. **Test > Kapalı test** bölümünde kanal oluştur, Türkiye'yi ekle, AAB dosyasını yükle.
3. Google hesabı e-postalarından bir test kullanıcısı listesi yap. Ayrılan olabileceği için 15-20 kişi çağır.
4. Sürümü incelemeye gönder. Onaylanınca katılım bağlantısını paylaş.
5. Herkes bağlantıdan **teste katılmalı** ve uygulamayı Play'den kurmalı. Listeye eklenmek tek başına yetmez.
6. Uygulamayı gerçekten kullanmalarını iste. Geri bildirimleri ve yaptığın düzeltmeleri not al, başvuruda sorulacak.

Test kullanıcılarına reklamlara tıklamamalarını söyle.

## 8. Üretime başvur ve yayınla

1. Şart dolunca Kontrol Paneli'nde **Üretim için başvur** düğmesine bas.
2. Kapalı testi, uygulamanın kimlere ne sunduğunu ve teste göre neleri değiştirdiğini kendi notlarınla anlat. İnceleme genellikle 7 gün veya daha kısa sürer. Kullanım yetersiz bulunursa teste devam etmen istenebilir.
3. Onaydan sonra **Üretim** bölümünde Türkiye'yi seç ve sürümü oluştur. Seçenek sunuluyorsa kademeli yayınla.

## 9. Yayından sonra

1. AdMob'da uygulamayı Play girişine bağla. Bağlantı uygulama incelemesini başlatır; genellikle 2-3 gün sürer ve bu sırada reklam gösterimi sınırlı olabilir.
2. app-ads.txt durumunu kontrol et.
3. Play Console'da Android vitals, yorumlar ve politika bildirimlerini izle.
4. Reklam gelirinin vergisi için bir mali müşavire danış.

## Kaynaklar

- [Yeni kişisel hesaplarda test şartı](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Play Console'a başlama](https://support.google.com/googleplay/android-developer/answer/6112435)
- [Uygulama oluşturma](https://support.google.com/googleplay/android-developer/answer/9859152)
- [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
- [Hedef API düzeyi](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Devlet bilgisi sunan uygulamalar](https://support.google.com/googleplay/android-developer/answer/9514050)
- [Hedef kitle](https://support.google.com/googleplay/android-developer/answer/9867159)
- [Veri güvenliği formu](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Mağaza görselleri](https://support.google.com/googleplay/android-developer/answer/9866151)
- [app-ads.txt](https://support.google.com/admob/answer/9363762)
- [AdMob izin mesajı](https://support.google.com/admob/answer/10113207)
- [AdMob uygulama incelemesi](https://support.google.com/admob/answer/10564477)
