# Şerit

Ehliyet teorik sınavına hazırlık uygulaması. Bütün sorular açık, üyelik ve abonelik yok, çalışmak için internet gerekmez. Flutter ile yazıldı, hedefi Google Play.

> Şerit bağımsız bir projedir. Millî Eğitim Bakanlığı veya başka bir resmî kurumla bağlantısı yoktur. Sorular özgündür, gerçek sınav soruları değildir. Güncel sınav bilgisi için: [esinav.meb.gov.tr](https://esinav.meb.gov.tr)

| Ana ekran | Kavşak | Sınav | Levhalar |
| --- | --- | --- | --- |
| ![Ana ekran](docs/ekran/ana.png) | ![Hareketli kavşak sorusu](docs/ekran/kavsak.png) | ![Deneme sınavı](docs/ekran/sinav.png) | ![Levha listesi](docs/ekran/levhalar.png) |

## Özellikler

- 830 açıklamalı soru: trafik 249, ilk yardım 165, araç tekniği 147, trafik adabı 100, levha 169
- 31 kısa ders
- Sınavla aynı dağılımda denemeler: 50 soru, 45 dakika, geçme notu 70. 10 sabit deneme, her seferinde yeni deneme ve 20 soruluk mini sınav
- Her soruda açıklama, yanlışları tekrar çözme ve favoriler
- Geçiş önceliğini gösteren hareketli kavşaklar
- Levhalar ve gösterge ışıkları için liste, kart ve test
- Sınav günü rehberi
- Günlük hedef, ilerleme ve geçme tahmini
- İsteğe bağlı günlük hatırlatma ve dosyaya alınan yedek; ikisi de sunucu kullanmaz
- Koyu tema ve yazı boyutu ayarı

## Reklam ilkeleri

Gelir yalnızca reklamdan gelir. Soru, sınav ve ders ekranlarında reklam yoktur.

- Banner yalnızca ana sekmelerin altında, ilk test bittikten sonra görünür.
- Geçiş reklamı yalnızca sonuç ekranından çıkarken gösterilebilir. İlk 3 testte ve 20 sorudan kısa testlerde çıkmaz. İki reklam arasında en az 12 dakika olur, günde en çok 4 kez gösterilir.
- İsteyen bir ödüllü reklam izleyip bütün reklamları 24 saat kapatabilir.

Sınırlar [`lib/core/ad_policy.dart`](lib/core/ad_policy.dart) içindedir ve testlerle denetlenir. Web sürümünde reklam yoktur.

## Kurulum

Flutter 3.50, Android SDK ve Java 21 gerekir.

```
git clone https://github.com/BerkayDuzgun/serit.git
cd serit
flutter pub get
flutter run
```

Windows'ta projeyi yolunda Türkçe karakter olmayan bir klasöre koy; Android'in C++ araçları yoksa derleyemez.

Depoda gerçek reklam kimliği yoktur, Google'ın test reklamları kullanılır. Kendi sürümünü yayınlayacaksan `lib/config.dart` içindeki adresleri ve Android paket adını değiştir, sonra [yayın rehberini](docs/play/yayin-rehberi.md) izle.

## Katkı

Sorular düz metin dosyalarındadır, kod bilmeden de düzeltebilirsin. [Katkı rehberini](CONTRIBUTING.md) oku ya da [hata bildir](https://github.com/BerkayDuzgun/serit/issues).

## Lisans

- Kod: [MIT](LICENSE)
- Levha görselleri: Wikimedia Commons, çoğu CC BY-SA 4.0. Her görselin sahibi ve lisansı [`KAYNAKLAR.txt`](assets/levhalar/KAYNAKLAR.txt) içinde.
- Barlow yazı tipi: [SIL Open Font License 1.1](assets/fonts/OFL.txt)

Kişisel verilerle ilgili bilgi: [Gizlilik politikası](PRIVACY.md)
