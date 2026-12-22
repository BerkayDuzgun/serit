/// Animasyonlu kavşak sahneleri. Yönler aracın GELDİĞİ koldur.
enum Arm { south, east, north, west }

enum Turn { straight, left, right }

enum Kind { car, ambulance, fire, tram, bicycle }

enum ArmSign { none, yield, stop, priority, red, green }

class Actor {
  const Actor(this.name, this.color, this.from, {this.turn = Turn.straight, this.kind = Kind.car});
  final String name;
  final int color;
  final Arm from;
  final Turn turn;
  final Kind kind;
}

class RoadScene {
  const RoadScene({
    required this.actors,
    this.signs = const {},
    this.roundabout = false,
    this.crosswalk = false,
    this.rails = false,
    this.waits = const {},
  });

  /// Doğru geçiş sırasıyla araçlar.
  final List<Actor> actors;
  final Map<Arm, ArmSign> signs;
  final bool roundabout;

  /// Güney kolunda yaya geçidi ve geçen bir yaya.
  final bool crosswalk;
  final bool rails;

  /// Animasyonda geçmeyip bekleyen araçların sırası (kırmızı ışık).
  final Set<int> waits;
}

const _mavi = 0xFF1F6FE0, _kirmizi = 0xFFD8352B, _yesil = 0xFF1E9A55;

const scenes = <String, RoadScene>{
  'sagdan': RoadScene(actors: [
    Actor('Kırmızı', _kirmizi, Arm.east),
    Actor('Mavi', _mavi, Arm.south),
  ]),
  'anayol': RoadScene(actors: [
    Actor('Mavi', _mavi, Arm.south),
    Actor('Kırmızı', _kirmizi, Arm.east),
  ], signs: {Arm.south: ArmSign.priority, Arm.east: ArmSign.yield}),
  'soladonus': RoadScene(actors: [
    Actor('Kırmızı', _kirmizi, Arm.north),
    Actor('Mavi', _mavi, Arm.south, turn: Turn.left),
  ]),
  'ambulans': RoadScene(actors: [
    Actor('Ambulans', 0xFFFFFFFF, Arm.west, kind: Kind.ambulance),
    Actor('Mavi', _mavi, Arm.south),
  ]),
  'tramvay': RoadScene(rails: true, actors: [
    Actor('Tramvay', 0xFFE9B53A, Arm.west, kind: Kind.tram),
    Actor('Mavi', _mavi, Arm.south),
  ]),
  'donel': RoadScene(roundabout: true, actors: [
    Actor('Kırmızı', _kirmizi, Arm.west),
    Actor('Mavi', _mavi, Arm.south),
  ]),
  'ucarac': RoadScene(actors: [
    Actor('Kırmızı', _kirmizi, Arm.east),
    Actor('Mavi', _mavi, Arm.south),
    Actor('Yeşil', _yesil, Arm.west),
  ]),
  'dur': RoadScene(actors: [
    Actor('Kırmızı', _kirmizi, Arm.west),
    Actor('Mavi', _mavi, Arm.south),
  ], signs: {Arm.south: ArmSign.stop, Arm.west: ArmSign.priority}),
  'bisiklet': RoadScene(actors: [
    Actor('Mavi', _mavi, Arm.south),
    Actor('Bisiklet', _yesil, Arm.east, kind: Kind.bicycle),
  ]),
  'yaya': RoadScene(crosswalk: true, actors: [
    Actor('Mavi', _mavi, Arm.south),
  ]),
  'itfaiye': RoadScene(actors: [
    Actor('Ambulans', 0xFFFFFFFF, Arm.south, kind: Kind.ambulance),
    Actor('İtfaiye', _kirmizi, Arm.east, kind: Kind.fire),
  ]),
  'isik': RoadScene(waits: {1}, actors: [
    Actor('Mavi', _mavi, Arm.south),
    Actor('Kırmızı', _kirmizi, Arm.east),
  ], signs: {Arm.south: ArmSign.green, Arm.east: ArmSign.red}),
  'anayoldonus': RoadScene(actors: [
    Actor('Mavi', _mavi, Arm.south),
    Actor('Kırmızı', _kirmizi, Arm.north, turn: Turn.left),
    Actor('Yeşil', _yesil, Arm.east),
  ], signs: {Arm.south: ArmSign.priority, Arm.north: ArmSign.priority, Arm.east: ArmSign.yield}),
  'karma': RoadScene(rails: true, actors: [
    Actor('Ambulans', 0xFFFFFFFF, Arm.north, kind: Kind.ambulance),
    Actor('Tramvay', 0xFFE9B53A, Arm.west, kind: Kind.tram),
    Actor('Mavi', _mavi, Arm.south),
  ]),
};
