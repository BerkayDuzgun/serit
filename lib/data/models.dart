/// Sınavdaki dört ders. [examCount], MEB MTSK e-Sınav Kılavuzu 2026 Tablo-1'e göredir.
enum Topic {
  trafik('Trafik ve Çevre', 23, ['trafik', 'trafik2', 'trafik3', 'trafik4', 'animasyon']),
  ilkyardim('İlk Yardım', 12, ['ilkyardim', 'ilkyardim2', 'ilkyardim3']),
  motor('Araç Tekniği', 9, ['motor', 'motor2', 'motor3']),
  adab('Trafik Adabı', 6, ['adab', 'adab2', 'adab3']);

  const Topic(this.title, this.examCount, this.files);
  final String title;
  final int examCount;

  /// `assets/sorular` içindeki soru dosyaları (uzantısız).
  final List<String> files;
}

const examQuestionCount = 50;
const examDuration = Duration(minutes: 45);
const examPassCorrect = 35;

class Question {
  const Question({
    required this.id,
    required this.topic,
    required this.sub,
    required this.text,
    required this.options,
    required this.explanation,
    this.sign,
    this.scene,
    this.light,
  });

  final String id;
  final Topic topic;
  final String sub;
  final String text;

  /// İlk seçenek her zaman doğru cevaptır; ekranda [optionOrder] ile karıştırılır.
  final List<String> options;
  final String explanation;
  final String? sign;
  final String? scene;
  final String? light;

  bool get hasVisual => sign != null || scene != null || light != null;
}

class TrafficSign {
  const TrafficSign(this.id, this.name, this.group, this.description);
  final String id;
  final String name;
  final SignGroup group;
  final String description;
  String get asset => 'assets/levhalar/$id.svg';
}

enum SignGroup {
  tehlike('Tehlike uyarı'),
  tanzim('Yasak ve kısıtlama'),
  mecburi('Mecburiyet'),
  oncelik('Geçiş önceliği'),
  bilgi('Bilgi');

  const SignGroup(this.title);
  final String title;
}

class DashLight {
  const DashLight(this.id, this.name, this.level, this.description);
  final String id;
  final String name;
  final LightLevel level;
  final String description;
  String get asset => 'assets/gostergeler/$id.svg';
}

enum LightLevel {
  kirmizi('Dur ve kontrol et'),
  sari('Dikkat, kontrol ettir'),
  bilgi('Bilgi amaçlı');

  const LightLevel(this.title);
  final String title;
}
