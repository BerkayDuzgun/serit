import 'models.dart';

const dashLights = <DashLight>[
  DashLight('fren', 'Fren sistemi / el freni', LightLevel.kirmizi,
      'El freni çekili ya da fren hidroliği eksik. El freni inikken yanıyorsa sürüşe devam etme.'),
  DashLight('yag', 'Yağ basıncı', LightLevel.kirmizi,
      'Motor yağının basıncı düşmüştür. Aracı güvenli yerde durdurup motoru hemen kapat.'),
  DashLight('hararet', 'Motor harareti', LightLevel.kirmizi,
      'Soğutma suyu aşırı ısınmıştır. Dur, motorun soğumasını bekle; radyatör kapağını sıcakken açma.'),
  DashLight('aku', 'Akü şarjı', LightLevel.kirmizi,
      'Akü şarj olmuyor. Kayış kopmuş ya da alternatör arızalanmış olabilir. Kayış su pompasını da çeviriyorsa motor hararet yapabilir.'),
  DashLight('airbag', 'Hava yastığı', LightLevel.kirmizi,
      'Hava yastığı sisteminde arıza vardır; kazada açılmayabilir. Bazı araçlarda sarı yanar.'),
  DashLight('kemer', 'Emniyet kemeri', LightLevel.kirmizi, 'Emniyet kemeri takılı değildir.'),
  DashLight('kapi', 'Kapı açık', LightLevel.kirmizi, 'Kapılardan biri ya da bagaj tam kapanmamıştır.'),
  DashLight('dortlu', 'Dörtlü ikaz', LightLevel.kirmizi,
      'Tüm sinyaller birlikte yanıp söner. Arıza ve tehlike durumlarında kullanılır.'),
  DashLight('motor', 'Motor arıza', LightLevel.sari,
      'Motor yönetimi ya da emisyon sisteminde arıza vardır. Kısa sürede servise başvur. Yanıp sönüyorsa gazı azalt ve güvenli yerde dur.'),
  DashLight('abs', 'ABS', LightLevel.sari,
      'ABS devre dışıdır. Normal fren çalışır, ancak ani frende tekerlekler kilitlenebilir.'),
  DashLight('esp', 'Patinaj / denge kontrolü', LightLevel.sari,
      'Yanıp sönüyorsa sistem devrededir (zemin kaygan). Sürekli yanıyorsa kapalı ya da arızalıdır.'),
  DashLight('lastik', 'Lastik basıncı', LightLevel.sari,
      'Lastiklerden en az birinin hava basıncı düşüktür.'),
  DashLight('kizdirma', 'Kızdırma bujisi (dizel)', LightLevel.sari,
      'Dizel motorda ön ısıtma sürüyor. Marş için ışığın sönmesini bekle.'),
  DashLight('yakit', 'Yakıt az', LightLevel.sari, 'Yakıt yedek seviyeye inmiştir.'),
  DashLight('sisarka', 'Arka sis lambası', LightLevel.sari,
      'Arka sis lambası açıktır. Yalnızca görüş çok azaldığında kullanılır.'),
  DashLight('sison', 'Ön sis lambası', LightLevel.bilgi, 'Ön sis lambaları açıktır.'),
  DashLight('kisafar', 'Kısa far', LightLevel.bilgi, 'Yakını gösteren farlar açıktır.'),
  DashLight('uzunfar', 'Uzun far', LightLevel.bilgi,
      'Uzağı gösteren farlar açıktır. Karşıdan araç gelirken kısa fara geç.'),
  DashLight('sinyal', 'Sinyal', LightLevel.bilgi, 'Dönüş sinyali çalışıyor.'),
];

/// `assets/sorular/motor.txt` içinde sorusu bulunmayan göstergeler: doğru cevap ve üç çeldirici.
const _lightOptions = <String, List<String>>{
  'kisafar': [
    'Kısa farların açık olduğunu',
    'Uzun farların açık olduğunu',
    'Arka sis lambasının açık olduğunu',
    'Bir far ampulünün yandığını',
  ],
  'sinyal': [
    'Dönüş sinyalinin çalıştığını',
    'Dört tekerlekten çekişin devrede olduğunu',
    'Yolun ilerisinde kavşak bulunduğunu',
    'Direksiyonun ortada olmadığını',
  ],
};

/// Yazılı soruların hiç sormadığı gösterge ışıkları için sorular. [written] içinde görseli geçen
/// ışık atlanır, böylece aynı soru iki kez çıkmaz.
List<Question> lightQuestions([Iterable<Question> written = const []]) => [
      for (final l in dashLights)
        if (_lightOptions[l.id] case final options? when written.every((q) => q.light != l.id))
          Question(
            id: 'li_${l.id}',
            topic: Topic.motor,
            sub: 'gosterge',
            text: 'Bu uyarı ışığı neyi bildirir?',
            light: l.id,
            options: options,
            explanation: l.description,
          ),
    ];
