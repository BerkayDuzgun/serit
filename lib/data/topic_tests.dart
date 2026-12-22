import 'dart:math';

import 'bank.dart';
import 'models.dart';
import 'signs.dart';

/// Bir testteki soru sayısı.
const topicTestSize = 10;

/// Bir konudan 10 soruluk numaralı test.
class TopicTest {
  const TopicTest(this.id, this.no, this.questions);

  /// Kayıtta kullanılan kimlik: `trafik.hiz.3`. Değişirse eski sonuçlar kaybolur.
  final String id;
  final int no;
  final List<Question> questions;
}

/// Aynı konudaki testler.
class TestGroup {
  const TestGroup(this.topic, this.key, this.title, this.tests);
  final Topic topic;
  final String key;
  final String title;
  final List<TopicTest> tests;
}

/// En iyi doğru sayısına göre yıldız: 7 doğru bir, 9 doğru iki, 10 doğru üç yıldız.
int testStars(int best) => best >= 10
    ? 3
    : best >= 9
        ? 2
        : best >= 7
            ? 1
            : 0;

/// Konu anahtarı, başlığı ve içine giren alt konu kodları; ekrandaki sırayla.
/// Az sorulu alt konular yakın konuyla birleşir. Anahtarlar kayıtta geçer, değiştirme.
const _groups = <Topic, List<(String, String, List<String>)>>{
  Topic.trafik: [
    ('animasyon', 'Animasyonlu sorular', []),
    ('tanim', 'Temel tanımlar', ['tanim']),
    ('kural', 'Genel kurallar', ['kural']),
    ('isaret', 'Trafik işaretleri ve ışıklı cihazlar', ['isaret']),
    ('gecis', 'Geçiş hakkı ve kavşaklar', ['gecis', 'kavsak']),
    ('hiz', 'Hız ve otoyol', ['hiz', 'otoyol']),
    ('sollama', 'Şerit kullanımı ve sollama', ['sollama', 'serit']),
    ('donus', 'Dönüşler ve manevralar', ['donus']),
    ('park', 'Duraklama ve park', ['park']),
    ('isik', 'Araç ışıkları, kış ve kötü hava', ['isik', 'kis']),
    ('yaya', 'Yaya, bisiklet ve motosiklet', ['yaya']),
    ('agir', 'Ağır taşıtlar ve yük', ['agir', 'yuk']),
    ('kaza', 'Kaza anında yapılacaklar', ['kaza']),
    ('belge', 'Belgeler ve sürücü belgesi', ['belge']),
    ('cevre', 'Çevre', ['cevre']),
    ('levha_tehlike', 'Levhalar: tehlike uyarı', []),
    ('levha_tanzim', 'Levhalar: yasak ve kısıtlama', []),
    ('levha_mecburi', 'Levhalar: mecburiyet ve öncelik', []),
    ('levha_bilgi', 'Levhalar: bilgi', []),
    ('levha_anlam', 'Levhalar: açıklamadan bul', ['levha']),
  ],
  Topic.ilkyardim: [
    ('temel', 'İlk yardımın temelleri', ['temel']),
    ('vucut', 'İnsan vücudu', ['vucut']),
    ('degerlendirme', 'Hasta ve yaralının değerlendirilmesi', ['degerlendirme']),
    ('tyd', 'Temel yaşam desteği', ['tyd']),
    ('tikanma', 'Solunum yolu tıkanması', ['tikanma']),
    ('bilinc', 'Bilinç bozuklukları', ['bilinc']),
    ('kanama', 'Kanama ve şok', ['kanama', 'sok']),
    ('yara', 'Yaralanmalar', ['yara']),
    ('yanik', 'Yanık, donma ve sıcak çarpması', ['yanik']),
    ('kirik', 'Kırık, çıkık ve burkulma', ['kirik']),
    ('zehir', 'Zehirlenme, sokma ve ısırma', ['zehir']),
    ('tasima', 'Taşıma teknikleri', ['tasima']),
  ],
  Topic.motor: [
    ('gosterge', 'Gösterge paneli', ['gosterge']),
    ('motor', 'Motor', ['motor']),
    ('yakit', 'Yakıt ve egzoz', ['yakit', 'egzoz']),
    ('sogutma', 'Soğutma sistemi', ['sogutma']),
    ('yaglama', 'Yağlama ve bakım', ['yaglama', 'bakim']),
    ('elektrik', 'Elektrik sistemi', ['elektrik']),
    ('aktarma', 'Güç aktarma', ['aktarma']),
    ('fren', 'Fren sistemi', ['fren']),
    ('lastik', 'Lastik ve süspansiyon', ['lastik', 'suspansiyon']),
    ('destek', 'Sürüş destekleri ve hibrit araçlar', ['destek', 'hibrit']),
  ],
  Topic.adab: [
    ('kavram', 'Temel kavramlar', ['kavram']),
    ('davranis', 'Doğru davranışlar', ['davranis']),
    ('iletisim', 'Trafikte iletişim', ['iletisim']),
    ('ofke', 'Öfke ve sürücü psikolojisi', ['ofke', 'psikoloji']),
    ('deger', 'Haklar ve değerler', ['deger', 'hak']),
  ],
};

/// Listede olmayan bir alt konu kodu gelirse sorular burada toplanır.
const _other = ('diger', 'Karışık sorular');

String _groupKey(Question q) {
  if (q.scene != null && q.topic == Topic.trafik) return 'animasyon';
  if (q.id.startsWith('lv_') && q.sign != null) {
    return switch (signGroupOf(q.sign!)) {
      SignGroup.tehlike => 'levha_tehlike',
      SignGroup.tanzim => 'levha_tanzim',
      SignGroup.mecburi || SignGroup.oncelik => 'levha_mecburi',
      SignGroup.bilgi => 'levha_bilgi',
    };
  }
  for (final (key, _, subs) in _groups[q.topic]!) {
    if (subs.contains(q.sub)) return key;
  }
  return _other.$1;
}

final _cache = Expando<Map<Topic, List<TestGroup>>>();

/// Bankadaki bütün sorular, ders ve konuya göre 10'ar soruluk testlere bölünmüş hâlde.
///
/// Sorular kimlik sırasıyla dizilir: daha büyük numarayla eklenen soru yalnızca konunun son
/// testini ve sonrasını etkiler, dolmuş testler aynı kalır. Son test, aynı konunun önceki
/// sorularıyla 10'a tamamlanır.
Map<Topic, List<TestGroup>> topicTests(QuestionBank bank) => _cache[bank] ??= _build(bank);

Map<Topic, List<TestGroup>> _build(QuestionBank bank) {
  final pools = <(Topic, String), List<Question>>{};
  for (final q in bank.all) {
    pools.putIfAbsent((q.topic, _groupKey(q)), () => []).add(q);
  }
  return {
    for (final t in Topic.values)
      t: [
        for (final (key, title) in [for (final g in _groups[t]!) (g.$1, g.$2), _other])
          if (pools[(t, key)] case final pool?) TestGroup(t, key, title, _split('${t.name}.$key', pool)),
      ],
  };
}

List<TopicTest> _split(String prefix, List<Question> pool) {
  pool.sort(QuestionBank.compareIds);
  return [
    for (var from = 0, no = 1; from < pool.length; from += topicTestSize, no++)
      TopicTest('$prefix.$no', no, List.unmodifiable(_fill(pool, from, no))),
  ];
}

List<Question> _fill(List<Question> pool, int from, int no) {
  final own = pool.sublist(from, min(from + topicTestSize, pool.length));
  final missing = topicTestSize - own.length;
  if (missing == 0) return own;
  return [...own, ...QuestionBank.stableShuffle(pool.take(from), no).take(missing)];
}
