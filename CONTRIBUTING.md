# Katkı rehberi

Kod bilmeden de katkı verebilirsin: sorular düz metin dosyalarında durur.

## Soru eklemek veya düzeltmek

Dosyalar `assets/sorular/` klasöründedir: `trafik.txt`, `ilkyardim.txt`, `motor.txt`, `adab.txt`.

```
@ tr121 hiz
? Soru metni?
+ Doğru cevap
- Yanlış cevap
- Yanlış cevap
- Yanlış cevap
! Cevabın kısa açıklaması.
```

- `@` satırında benzersiz bir kimlik ve alt konu yazar. Yayımlanmış bir kimliği değiştirme; kullanıcıların kayıtları ona bağlıdır.
- Doğru şık bir tane, yanlış şık üç tanedir. Uygulama şıkları karıştırır, bu yüzden "A ve B" ya da "hepsi" gibi şıklar yazma. Doğru şık hep en uzun şık olmasın.
- Her alan tek satırdır. `#` ile başlayan satırlar okunmaz.
- Görsel eklemek için sorunun altına ayrı bir satırda şunlardan birini yaz: `light: yag` (gösterge ışığı), `sign: TT-2` (levha), `scene: sagdan` (kavşak sahnesi).

### İçerik kuralları

- Soruyu kendin yaz. Başka uygulama, kitap ya da siteden soru kopyalama.
- Kural sorularında kaynağını (kanun maddesi, yönetmelik, MEB kılavuzu) çekme isteğinde belirt.
- Ceza tutarı ve yıla göre değişen başka bilgiler sorma.
- Katkıların projenin MIT lisansıyla yayımlanır. Yeni levha görseli eklersen kaynağını ve lisansını `assets/levhalar/KAYNAKLAR.txt` dosyasına yaz.

Levhalar `lib/data/signs.dart`, kavşak sahneleri `lib/data/scenes.dart`, konu anlatımları `assets/dersler/dersler.txt` içindedir. Her levhanın anlam sorusu listeden kendiliğinden üretilir.

## Göndermeden önce

```
flutter analyze
flutter test
```

Testler soru biçimini, kimlikleri, görsel başvurularını ve sınav dağılımını denetler.
