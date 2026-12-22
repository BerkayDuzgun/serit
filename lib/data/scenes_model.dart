/// Sahne veri modeli. İki tür sahne vardır:
///
/// * [RoadScene]: dört yollu, T ya da dönel kavşakta kimin önce geçtiğini gösterir.
///   Araçlar [RoadScene.actors] sırasıyla teker teker geçer.
/// * [Film]: zaman çizelgeli serbest sahne. 0. saniye soru anıdır; öncesi giriş hareketi,
///   sonrası cevaptan sonra oynayan doğru davranıştır.
///
/// Düzlem 270 x 200 birimdir, (0, 0) ortadır, x sağa, y aşağı artar. Otomobil 14 x 27 birimdir.
/// Yatay yolda doğuya giden araç alt şeritte (y = 13), batıya giden üst şeritte (y = -13) sürer.
library;

const mavi = 0xFF1F6FE0;
const kirmizi = 0xFFD8352B;
const yesil = 0xFF1E9A55;
const sari = 0xFFE9B53A;
const beyaz = 0xFFF4F6F8;
const gri = 0xFF8B95A1;
const turuncu = 0xFFE07B1F;

/// Yönler aracın GELDİĞİ koldur.
enum Arm { south, east, north, west }

/// [back]: geldiği yola geri dönüş (U dönüşü).
enum Turn { straight, left, right, back }

enum Side { left, right }

enum Kind {
  car,
  ambulance,
  fire,
  tram,
  bicycle,
  police,
  van,
  truck,
  tanker,
  bus,
  schoolBus,
  tractor,
  motorcycle,
  train,
  person,
  child,
  blind,
}

enum ArmSign { none, yield, stop, priority, red, green }

class Actor {
  const Actor(this.name, this.color, this.from,
      {this.turn = Turn.straight, this.kind = Kind.car, this.inside = false, this.siren = true});
  final String name;
  final int color;
  final Arm from;
  final Turn turn;
  final Kind kind;

  /// Dönel kavşakta: araç zaten kavşağın içindedir.
  final bool inside;

  /// Geçiş üstünlüğü olan araçlarda tepe lambası ve siren açık mı?
  final bool siren;
}

class RoadScene {
  const RoadScene({
    required this.actors,
    this.signs = const {},
    this.roundabout = false,
    this.crosswalk = false,
    this.rails = false,
    this.median = false,
    this.closed = const {},
    this.waits = const {},
  });

  /// Doğru geçiş sırasıyla araçlar.
  final List<Actor> actors;
  final Map<Arm, ArmSign> signs;
  final bool roundabout;

  /// Güney kolunda yaya geçidi ve geçen bir yaya.
  final bool crosswalk;

  /// Doğu-batı yolunda tramvay hattı.
  final bool rails;

  /// Doğu-batı yolu ortadan refüjle bölünmüştür.
  final bool median;

  /// Bulunmayan kollar (T kavşak).
  final Set<Arm> closed;

  /// Animasyonda geçmeyip bekleyen araçların sırası (kırmızı ışık).
  final Set<int> waits;
}

/// Zaman çizelgeli sahne.
class Film extends RoadScene {
  const Film({
    required this.about,
    required this.after,
    required this.stage,
    required this.cast,
    this.intro = 0,
    this.length = 5,
    this.night = false,
    this.rain = false,
  }) : super(actors: const []);

  /// Cevaptan önce ekran okuyucuya söylenen durum. Cevabı ele vermez.
  final String about;

  /// Cevaptan sonra canlanan davranışın anlatımı.
  final String after;
  final List<Piece> stage;
  final List<Mover> cast;

  /// Sorudan önce oynayan giriş (saniye) ve cevaptan sonraki bölüm (saniye).
  final double intro, length;
  final bool night, rain;
}

// --- Zaman ve hareket ---

/// [t] saniyesindeki değer. Anlamı kullanıldığı yere göre açı, uzaklık ya da açık/kapalıdır.
class At {
  const At(this.t, this.v);
  final double t, v;
}

/// [t] saniyesinde (x, y) konumu.
class P {
  const P(this.t, this.x, this.y);
  final double t, x, y;
}

class Blink {
  const Blink(this.side, [this.from = -99, this.to = 99]);
  final Side side;
  final double from, to;
}

/// Noktalar arasında yumuşak ilerleyen araç ya da yaya. Tek nokta verilirse park hâlindedir.
class Mover {
  const Mover(
    this.name,
    this.color,
    this.way, {
    this.kind = Kind.car,
    this.face = 90,
    this.aim = const [],
    this.blinks = const [],
    this.beam = const [],
    this.lamp = const [],
    this.siren = true,
    this.cone = false,
    this.appear = -99,
  });
  final String name;
  final int color;
  final List<P> way;
  final Kind kind;

  /// Hiç hareket etmiyorsa baktığı yön: 0 yukarı, 90 sağ, 180 aşağı, 270 sol.
  final double face;

  /// Verilirse yön hareketten değil buradan okunur (geri manevra).
  final List<At> aim;
  final List<Blink> blinks;

  /// Far: 0 kapalı, 1 yakını, 2 uzağı gösteren.
  final List<At> beam;

  /// Okul taşıtının DUR ışığı: 0 kapalı, 1 yanıyor.
  final List<At> lamp;
  final bool siren;

  /// Sürücünün kör noktalarını göster.
  final bool cone;

  /// Bu saniyeden önce görünmez (araçtan inen yolcu).
  final double appear;
}

/// Kavşakta hazır yolu izleyen araç. [trip] değerleri bekleme noktasına göre uzaklıktır:
/// 0 dur çizgisinin gerisi, eksi değer yaklaşma, artı değer kavşağa giriş.
class Trip extends Mover {
  const Trip(
    String name,
    int color,
    this.from,
    this.trip, {
    this.turn = Turn.straight,
    this.ring = false,
    super.kind,
    super.blinks,
    super.siren,
  }) : super(name, color, const []);
  final Arm from;
  final List<At> trip;
  final Turn turn;

  /// Dönel kavşak yolu.
  final bool ring;
}

// --- Dekor ---

abstract class Piece {
  const Piece();
}

/// Asfalt. 4 sayı düz yol, 6 sayı tek denetim noktalı eğri, 8 sayı iki denetim noktalı eğridir.
class Road extends Piece {
  const Road(this.pts, {this.w = 52, this.curb = true});
  final List<double> pts;
  final double w;
  final bool curb;
}

/// Yol çizgisi; noktalar [Road] ile aynı biçimdedir.
class Line extends Piece {
  const Line(this.pts, {this.dash = false, this.w = 1.6});
  final List<double> pts;
  final bool dash;
  final double w;
}

/// Kavşak zemini.
class Cross extends Piece {
  const Cross({
    this.closed = const {},
    this.ring = false,
    this.zebras = const {},
    this.stops = const {Arm.south, Arm.east, Arm.north, Arm.west},
    this.rails = false,
    this.median = false,
  });
  final Set<Arm> closed, zebras, stops;
  final bool ring, rails, median;
}

/// Yaya geçidi; (x, y) ortası. [across] true ise yaya yatay yürür.
class Zebra extends Piece {
  const Zebra(this.x, this.y, {this.w = 18, this.h = 50, this.across = false});
  final double x, y, w, h;
  final bool across;
}

/// Bina, cep, park yeri gibi dikdörtgenler; (x, y) ortası.
class Box extends Piece {
  const Box(this.x, this.y, this.w, this.h, this.color,
      {this.r = 3, this.tall = false, this.under = false, this.text = ''});
  final double x, y, w, h, r;
  final int color;
  final bool tall;

  /// Yolların altında kalan alan (su, tarla).
  final bool under;
  final String text;
}

class Rail extends Piece {
  const Rail(this.x1, this.y1, this.x2, this.y2);
  final double x1, y1, x2, y2;
}

enum Thing { tree, cone, hydrant, pole }

class Prop extends Piece {
  const Prop(this.thing, this.x, this.y);
  final Thing thing;
  final double x, y;
}

/// Gerçek levha görseli; [id] `assets/levhalar` içindeki dosya adıdır.
class Post extends Piece {
  const Post(this.id, this.x, this.y, {this.size = 26});
  final String id;
  final double x, y, size;
}

/// Yolun eğimini gösteren oklar; [deg] yokuşun çıktığı yöndür (90 sağ).
class Slope extends Piece {
  const Slope(this.x, this.y, this.w, this.h, this.deg);
  final double x, y, w, h, deg;
}

/// Yol yüzeyindeki yön oku.
class Arrow extends Piece {
  const Arrow(this.x, this.y, this.deg);
  final double x, y, deg;
}

// --- Zamanla değişen dekor ---

enum Light { off, red, redYellow, yellow, green, flashRed, flashYellow }

class Phase {
  const Phase(this.t, this.light);
  final double t;
  final Light light;
}

/// Trafik ışığı. [rail] true ise demir yolu geçidinin çift kırmızı ışığıdır.
class Lamp extends Piece {
  const Lamp(this.x, this.y, this.phases, {this.rail = false});
  final double x, y;
  final List<Phase> phases;
  final bool rail;
}

/// Bariyer: (x, y) direk, (dx, dy) kapalı kolun ucu. [shut] 0 açık, 1 kapalı.
class Gate extends Piece {
  const Gate(this.x, this.y, this.dx, this.dy, this.shut);
  final double x, y, dx, dy;
  final List<At> shut;
}

/// Trafik görevlisi. Kol açıları: 0 aşağıda, 90 yana açık, 180 yukarıda.
class Officer extends Piece {
  const Officer(this.x, this.y, {required this.left, required this.right});
  final double x, y;
  final List<At> left, right;
}

/// Kısa yazı balonu.
class Say extends Piece {
  const Say(this.text, this.x, this.y, [this.from = 0.01, this.to = 99]);
  final String text;
  final double x, y, from, to;
}

/// Ölçü oku. [follow] verilirse o sıradaki oyuncuyla birlikte kayar.
class Ruler extends Piece {
  const Ruler(this.text, this.x1, this.y1, this.x2, this.y2,
      {this.from = 0.01, this.to = 99, this.follow = -1});
  final String text;
  final double x1, y1, x2, y2, from, to;
  final int follow;
}

/// Doğru ya da yanlış işareti.
class Tick extends Piece {
  const Tick(this.x, this.y, this.ok, [this.from = 0.01, this.to = 99]);
  final double x, y, from, to;
  final bool ok;
}

/// Sürücünün göremediği alan; [until] saniyesinde açılır.
class Fog extends Piece {
  const Fog(this.x, this.y, this.w, this.h, this.until);
  final double x, y, w, h, until;
}
