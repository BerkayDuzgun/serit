import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets/common.dart';

const _guide = <(String, List<String>)>[
  ('Adım adım', [
    '1. Kursunda teorik dersleri tamamla.',
    '2. Sınav ücretini yatır, dekontu kursuna ver. Başvuruyu kursun yapar.',
    '3. Randevu sistemi sana en yakın tarih ve saati verir. Yerini giriş belgende görürsün.',
    '4. Sınavda kimlik bilgilerini onayla, 50 soruyu ekrandan işaretle.',
    '5. Geçersen direksiyon eğitimine başlarsın.',
  ]),
  ('Sınavın yapısı', [
    '50 soru, 45 dakika. İlk Yardım 12, Trafik ve Çevre 23, Araç Tekniği 9, Trafik Adabı 6 soru.',
    'Her soruda 4 seçenek vardır. İşaretlemeler ekrana dokunarak yapılır.',
    'İşitme engelli adaylar soruları işaret diliyle izleyebilir ve 15 dakika ek süre alır. Bunun için kursunun bilgiyi sınavdan en az 48 saat önce sisteme işlemesi gerekir.',
    'Sınavı başka bir dilde almak için de seçim en az 48 saat önce kursa bildirilir.',
  ]),
  ('Puanlama', [
    'Puan = doğru sayısı / soru sayısı x 100. Geçmek için 70 gerekir, bu da 35 doğru demektir.',
    'Yanlış cevaplar puanı düşürmez. Boş soru bırakma.',
  ]),
  ('Kaç hakkın var?', [
    'Teorik sınava ilk girişinle birlikte toplam 4 hakkın vardır. Yeniden derse girmen gerekmez, her sınav için yalnızca sınav ücreti ödersin.',
    'Son hakkının randevusunu, grubunun başlama tarihinden itibaren 90 gün içinde alman gerekir.',
    'Dört hak da biterse kursa yeniden kayıt yaptırırsın.',
    'Hastalık gibi belgeli bir nedenle sınavı kaçırdıysan raporu 2 iş günü içinde kursuna ver. Dört hakkın sonunda bir kez mazeret sınavına girebilirsin.',
  ]),
  ('Yanında bulundur', [
    'Geçerli kimlik belgesi: süresi dolmamış T.C. kimlik kartı veya pasaport.',
    'Fotoğraflı e-Sınav giriş belgesi. Kursundan alabilirsin.',
    'T.C. kimlik kartın yoksa giriş belgende hem kursun hem millî eğitim müdürlüğünün mührü ve imzası bulunmalıdır.',
    'Telefon, her tür saat, çanta, cüzdan, kulaklık, takı ve not kâğıdı salona alınmaz. Alyans, anahtarlıksız anahtar, kâğıt para, ulaşım kartı ve etiketsiz şeffaf şişede su serbesttir.',
  ]),
  ('Sınav günü', [
    'Sınav saatinden en geç 30 dakika önce salonda hazır ol.',
    'Başlama saatinden 15 dakika sonra gelen aday salona alınmaz. Geç gelene ek süre verilmez.',
    'İlk 15 dakikada salondan çıkılmaz. Sonrasında sınavı erken bitirebilirsin.',
    'Başlamadan önce ekrandaki ad, soyad ve kimlik numarasının sana ait olduğunu kontrol et. Başkasının bilgisayarında sınavı başlatırsan sınavın iptal edilir.',
    'Çıkmadan önce yoklama listesini ve cevap kâğıdını imzala, giriş belgeni görevliye bırak. İmza eksikse sınav geçersiz sayılır.',
    'Elektrik veya bilgisayar sorunu yüzünden bitiremezsen görevlilerin tutanak tutmasını iste. Uygun görülürse yeni randevu verilir.',
  ]),
  ('Randevu', [
    'Belgeli mazeretin varsa randevunu en geç 24 saat önce il/ilçe millî eğitim müdürlüğüne başvurarak değiştirebilirsin.',
    'Randevuya gitmezsen bir sınav hakkın kullanılmış sayılır ve ücret iade edilmez.',
  ]),
  ('Sonuç ve itiraz', [
    'Sonucunu sınav merkezindeki kiosktan veya esinav.meb.gov.tr adresinden öğrenirsin.',
    'Sorular ve cevap anahtarı yayımlanmaz.',
    'Sonuca veya sorulara itiraz, sonuç yayımlandıktan sonraki 5 takvim günü içinde ve ücretli olarak eitiraz.meb.gov.tr üzerinden yapılır.',
    'Sınavın uygulanışıyla ilgili itiraz ise dilekçeyle, il veya ilçe millî eğitim müdürlüğüne şahsen yapılır.',
  ]),
];

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sınav rehberi')),
        body: SafeArea(
          child: PageWidth(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
              for (final (h, items) in _guide) ...[
                Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 6),
                    child: Text(h, style: context.t.titleLarge)),
                for (final i in items)
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5), child: Text(i, style: context.t.bodyLarge)),
              ],
              const SizedBox(height: 24),
              Text('Kaynak: MEB, MTSK e-Sınavı Başvuru ve Uygulama Kılavuzu 2026 ve Özel Motorlu Taşıt Sürücüleri Kursu Yönetmeliği. Ücretler ve kurallar değişebilir; sınavdan önce resmî siteyi kontrol et.',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                  onPressed: () =>
                      launchUrl(Uri.parse('https://esinav.meb.gov.tr'), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 19),
                  label: const Text('esinav.meb.gov.tr')),
            ]),
          ),
        ),
      );
}
