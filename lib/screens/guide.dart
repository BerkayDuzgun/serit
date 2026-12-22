import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets/common.dart';

const _guide = <(String, List<String>)>[
  ('Sınavın yapısı', [
    '50 soru, 45 dakika. İlk Yardım 12, Trafik ve Çevre 23, Araç Tekniği 9, Trafik Adabı 6 soru.',
    'Her soruda 4 seçenek vardır. İşaretlemeler ekrana dokunarak yapılır.',
    'İşitme engelli adaylara 15 dakika ek süre verilir.',
  ]),
  ('Puanlama', [
    'Puan = doğru sayısı / soru sayısı x 100. Geçmek için 70 gerekir, bu da 35 doğru demektir.',
    'Yanlış cevaplar puanı düşürmez. Boş soru bırakma.',
  ]),
  ('Yanında bulundur', [
    'Geçerli kimlik belgesi: süresi dolmamış T.C. kimlik kartı veya pasaport.',
    'Fotoğraflı e-Sınav giriş belgesi. Kursundan alabilirsin.',
    'Telefon, akıllı saat gibi elektronik cihazlarla sınava girilmez.',
  ]),
  ('Sınav günü', [
    'Sınav saatinden en geç 30 dakika önce binada ol.',
    'Başlama saatinden 15 dakika sonra gelen aday salona alınmaz. Geç gelene ek süre verilmez.',
    'İlk 15 dakikada salondan çıkılmaz. Sonrasında sınavı erken bitirebilirsin.',
    'Başlamadan önce ekrandaki ad, soyad ve kimlik numarasının sana ait olduğunu kontrol et.',
  ]),
  ('Randevu', [
    'Belgeli mazeretin varsa randevunu en geç 24 saat önce il/ilçe millî eğitim müdürlüğüne başvurarak değiştirebilirsin.',
    'Randevuya gitmezsen bir sınav hakkın kullanılmış sayılır ve ücret iade edilmez.',
  ]),
  ('Sonuç ve itiraz', [
    'Sonucunu sınav merkezindeki kiosktan veya esinav.meb.gov.tr adresinden öğrenirsin.',
    'İtiraz, sonuç yayımlandıktan sonraki 5 takvim günü içinde ve ücretli olarak eitiraz.meb.gov.tr üzerinden yapılır.',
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
              Text('Kaynak: MEB, MTSK e-Sınavı Başvuru ve Uygulama Kılavuzu 2026. Kurallar değişebilir; sınavdan önce resmî siteyi kontrol et.',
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
