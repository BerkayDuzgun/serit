import 'scenes_model.dart';

/// Kavşak sahneleri: T kavşak, dönel kavşak, ışıklı kavşak, trafik görevlisi, geçiş üstünlüğü.
const kavsakSahneleri = <String, RoadScene>{
  // --- T kavşak ---
  't_sag': RoadScene(closed: {Arm.north}, actors: [
    Actor('Kırmızı', kirmizi, Arm.east),
    Actor('Mavi', mavi, Arm.south, turn: Turn.left),
  ]),
  't_tali': RoadScene(closed: {Arm.north}, actors: [
    Actor('Kırmızı', kirmizi, Arm.east),
    Actor('Yeşil', yesil, Arm.west),
    Actor('Mavi', mavi, Arm.south, turn: Turn.left),
  ], signs: {Arm.south: ArmSign.yield, Arm.east: ArmSign.priority, Arm.west: ArmSign.priority}),
  't_sola': RoadScene(closed: {Arm.north}, actors: [
    Actor('Kırmızı', kirmizi, Arm.west),
    Actor('Mavi', mavi, Arm.east, turn: Turn.left),
  ]),
  't_anadan': RoadScene(closed: {Arm.north}, actors: [
    Actor('Mavi', mavi, Arm.west, turn: Turn.right),
    Actor('Kırmızı', kirmizi, Arm.south, turn: Turn.right),
  ], signs: {Arm.south: ArmSign.stop, Arm.east: ArmSign.priority, Arm.west: ArmSign.priority}),

  // --- Dönel kavşak ---
  'donel_sag': RoadScene(roundabout: true, actors: [Actor('Mavi', mavi, Arm.south, turn: Turn.right)]),
  'donel_sol': RoadScene(roundabout: true, actors: [Actor('Mavi', mavi, Arm.south, turn: Turn.left)]),
  'donel_u': RoadScene(roundabout: true, actors: [Actor('Mavi', mavi, Arm.south, turn: Turn.back)]),

  // --- Dönüşler ---
  'sag_dar': RoadScene(actors: [Actor('Mavi', mavi, Arm.south, turn: Turn.right)]),
  'sol_genis': RoadScene(actors: [Actor('Mavi', mavi, Arm.south, turn: Turn.left)]),
  'u_karsi': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.north),
    Actor('Mavi', mavi, Arm.south, turn: Turn.back),
  ]),
  'tali_iki': RoadScene(actors: [
    Actor('Kırmızı', kirmizi, Arm.east),
    Actor('Mavi', mavi, Arm.south),
    Actor('Yeşil', yesil, Arm.north, turn: Turn.left),
  ], signs: {
    Arm.east: ArmSign.priority,
    Arm.west: ArmSign.priority,
    Arm.south: ArmSign.yield,
    Arm.north: ArmSign.yield,
  }),

  // --- Araç cinsine ve yola göre öncelik ---
  'traktor': RoadScene(actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Traktör', yesil, Arm.east, kind: Kind.tractor),
  ]),
  'motosiklet_sag': RoadScene(actors: [
    Actor('Motosiklet', kirmizi, Arm.east, kind: Kind.motorcycle),
    Actor('Mavi', mavi, Arm.south),
  ]),
  'bolunmus': RoadScene(median: true, closed: {Arm.north}, actors: [
    Actor('Kırmızı', kirmizi, Arm.west),
    Actor('Mavi', mavi, Arm.south, turn: Turn.right),
  ]),
  'tram_yol': RoadScene(rails: true, closed: {Arm.north}, actors: [
    Actor('Kırmızı', kirmizi, Arm.west),
    Actor('Mavi', mavi, Arm.south, turn: Turn.right),
  ]),
  'tram_sola': RoadScene(rails: true, actors: [
    Actor('Tramvay', sari, Arm.west, kind: Kind.tram),
    Actor('Mavi', mavi, Arm.east, turn: Turn.left),
  ]),

  // --- Geçiş üstünlüğü ---
  'polis_itfaiye': RoadScene(actors: [
    Actor('İtfaiye', kirmizi, Arm.south, kind: Kind.fire),
    Actor('Polis', beyaz, Arm.east, kind: Kind.police),
  ]),
  'ust_uclu': RoadScene(actors: [
    Actor('Ambulans', beyaz, Arm.south, kind: Kind.ambulance),
    Actor('İtfaiye', kirmizi, Arm.west, kind: Kind.fire),
    Actor('Polis', beyaz, Arm.north, kind: Kind.police),
  ]),
  'sirensiz': RoadScene(actors: [
    Actor('Mavi', mavi, Arm.south),
    Actor('Ambulans', beyaz, Arm.west, kind: Kind.ambulance, siren: false),
  ]),
  'ust_bosalt': Film(
    about: 'Mavi araç kavşağın ortasında. Arkasından sireni ve tepe lambası çalışan ambulans geliyor.',
    after: 'Mavi araç kavşaktan çıkıyor, biraz ilerleyip yolun sağında duruyor. Ambulans yanından geçiyor.',
    intro: 2,
    length: 5.5,
    stage: [Cross()],
    cast: [
      Mover('Mavi', mavi, [P(-2, 13, 100), P(0, 13, 8), P(1.2, 14, -36), P(2, 18, -62), P(2.7, 18, -78), P(5.5, 18, -78)],
          blinks: [Blink(Side.right, .4, 3)]),
      Mover('Ambulans', beyaz, [P(-1, 13, 150), P(0, 13, 80), P(1.5, 10, 45), P(2.9, 0, -20), P(4.4, 0, -140)],
          kind: Kind.ambulance),
    ],
  ),

  // --- Işıklı kavşak ---
  'isik_sari': Film(
    about: 'Mavi araç ışıklı kavşağa yaklaşıyor. Kavşağa henüz varmadan yeşil ışık sarıya dönüyor.',
    after: 'Mavi araç dur çizgisinin gerisinde duruyor. Kırmızı ışık yanıyor, yandaki yolun aracı geçiyor.',
    intro: 2,
    length: 5.5,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.green), Phase(0, Light.yellow), Phase(1.8, Light.red)]),
      Lamp(50, -46, [Phase(-9, Light.red), Phase(2.4, Light.redYellow), Phase(3, Light.green)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-2, -98), At(0, -28), At(1.5, 0), At(5.5, 0)]),
      Trip('Kırmızı', kirmizi, Arm.east, [At(-9, 0), At(3.1, 0), At(5.5, 215)]),
    ],
  ),
  'isik_sarikirmizi': Film(
    about: 'Mavi araç kırmızı ışıkta bekliyor. Kırmızı ışıkla birlikte sarı ışık yanıyor.',
    after: 'Mavi araç yerinde bekliyor, yeşil ışık yanınca kalkıyor.',
    intro: 2,
    length: 4.4,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.red), Phase(-.4, Light.redYellow), Phase(1.6, Light.green)]),
      Lamp(-50, 46, [Phase(-9, Light.green), Phase(-1.6, Light.yellow), Phase(-.9, Light.red)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-9, 0), At(1.9, 0), At(5, 180)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-2.2, 0), At(0, 215)]),
    ],
  ),
  'isik_dolu': Film(
    about: 'Mavi araca yeşil ışık yanıyor. Kavşağın karşı çıkışında araçlar birikmiş, boş yer yok.',
    after: 'Mavi araç kavşağa girmeden bekliyor. Karşıdaki araçlar ilerleyip yer açılınca geçiyor.',
    intro: 1.6,
    length: 6,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.green)]),
      Lamp(50, -46, [Phase(-9, Light.red)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.6, -70), At(0, 0), At(4, 0), At(6.5, 180)]),
      Mover('Yeşil', yesil, [P(-9, 13, -46), P(2.6, 13, -46), P(4.6, 13, -140)], face: 0),
      Mover('Sarı', sari, [P(-9, 13, -80), P(2, 13, -80), P(3.6, 13, -150)], face: 0),
      Trip('Kırmızı', kirmizi, Arm.east, [At(-9, 0), At(9, 0)]),
    ],
  ),
  'isik_sagyaya': Film(
    about: 'Mavi araca yeşil ışık yanıyor, sağa dönecek. Döneceği yolun yaya geçidinde yayalar yürüyor.',
    after: 'Mavi araç yaya geçidinden önce duruyor, yayalar karşıya geçince dönüşünü tamamlıyor.',
    intro: 1.8,
    length: 5.5,
    stage: [
      Cross(zebras: {Arm.east}),
      Lamp(41, 74, [Phase(-9, Light.green)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.8, -90), At(0, 0), At(1.2, 33), At(3.9, 33), At(6, 175)],
          turn: Turn.right, blinks: [Blink(Side.right, -99, 5)]),
      Mover('Yaya', turuncu, [P(-1.6, 40, -44), P(3.4, 40, 38), P(4.4, 40, 46)], kind: Kind.person),
      Mover('Çocuk', sari, [P(-1.4, 47, -46), P(3.6, 47, 38), P(4.6, 47, 46)], kind: Kind.child),
    ],
  ),
  'isik_faskirmizi': Film(
    about: 'Mavi aracın önündeki ışık cihazında kırmızı ışık yanıp sönüyor. Soldan bir araç geliyor.',
    after: 'Mavi araç tam duruyor, yolu kontrol ediyor, kırmızı araç geçtikten sonra ilerliyor.',
    intro: 1.6,
    length: 5.5,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.flashRed)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.6, -85), At(0, -26), At(1.2, 0), At(3.6, 0), At(6, 180)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-1.6, -98), At(0, -60), At(3.4, 215)]),
    ],
  ),
  'isik_fassari': Film(
    about: 'Mavi aracın önündeki ışık cihazında sarı ışık yanıp sönüyor. Sağdaki yoldan bir araç yaklaşıyor.',
    after: 'Mavi araç yavaşlıyor, kırmızı araca yol veriyor, sonra dikkatle geçiyor.',
    intro: 1.6,
    length: 5.2,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.flashYellow)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.6, -90), At(0, -28), At(2.4, -4), At(3.2, 4), At(5.8, 180)]),
      Trip('Kırmızı', kirmizi, Arm.east, [At(-1.6, -98), At(0, -50), At(2.9, 215)]),
    ],
  ),
  'isik_ambulans': Film(
    about: 'Mavi araca yeşil ışık yanıyor. Soldaki yoldan sireni ve tepe lambası çalışan ambulans geliyor.',
    after: 'Mavi araç yeşil ışığa rağmen duruyor, ambulans geçtikten sonra ilerliyor.',
    intro: 1.6,
    length: 5,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.green)]),
      Lamp(-50, 46, [Phase(-9, Light.red)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.6, -95), At(0, -28), At(1.3, 0), At(3.2, 0), At(5.5, 180)]),
      Trip('Ambulans', beyaz, Arm.west, [At(-1, -98), At(0, -45), At(3, 220)], kind: Kind.ambulance),
    ],
  ),
  'isik_sag': Film(
    about: 'Mavi araç sağa dönmek istiyor. Işık kırmızı, sağa dönüş için ayrı bir oklu ışık ya da levha yok.',
    after: 'Mavi araç kırmızı ışıkta bekliyor, yeşil yanınca sağa dönüyor.',
    intro: 1.6,
    length: 5.6,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.red), Phase(2.6, Light.redYellow), Phase(3.3, Light.green)]),
      Lamp(-50, 46, [Phase(-9, Light.green), Phase(1.6, Light.yellow), Phase(2.2, Light.red)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.6, -75), At(0, 0), At(3.6, 0), At(6, 175)],
          turn: Turn.right, blinks: [Blink(Side.right, -99, 5.2)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-1.6, -98), At(0, -40), At(2.4, 215)]),
    ],
  ),

  // --- Trafik görevlisi ---
  'gorevli_yan': Film(
    about: 'Trafik görevlisi iki kolunu yana açmış; kolları doğu ve batı yönlerini gösteriyor. '
        'Mavi araç güneyde, kırmızı batıda, yeşil doğuda bekliyor.',
    after: 'Kolların doğrultusundaki kırmızı ve yeşil araçlar geçiyor. Mavi araç bekliyor.',
    length: 5,
    stage: [
      Cross(),
      Officer(-46, -48, left: [At(0, 90)], right: [At(0, 90)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-9, 0), At(9, 0)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-9, 0), At(.6, 0), At(3.6, 215)]),
      Trip('Yeşil', yesil, Arm.east, [At(-9, 0), At(1, 0), At(4.2, 215)]),
    ],
  ),
  'gorevli_dik': Film(
    about: 'Trafik görevlisi bir kolunu dik olarak yukarı kaldırıyor. Mavi araç kavşağa yaklaşıyor, '
        'kırmızı araç kavşağın içinde.',
    after: 'Kavşağın içindeki kırmızı araç geçişini tamamlıyor. Mavi araç kavşağa girmeden duruyor.',
    intro: 1.8,
    length: 4.5,
    stage: [
      Cross(),
      Officer(-46, -48, left: [At(0, 8)], right: [At(-1.2, 8), At(-.4, 175)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.8, -98), At(0, -28), At(1.4, 0), At(9, 0)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-1.8, -60), At(0, 40), At(2.6, 215)]),
    ],
  ),
  'gorevli_isik': Film(
    about: 'Mavi araca yeşil ışık yanıyor. Aynı kavşaktaki trafik görevlisi iki kolunu yana açmış; '
        'mavi araç görevlinin önünde kalıyor.',
    after: 'Mavi araç yeşil ışığa rağmen görevlinin işaretine uyup bekliyor. Kırmızı araç geçiyor.',
    intro: 1.4,
    length: 5,
    stage: [
      Cross(),
      Lamp(41, 50, [Phase(-9, Light.green)]),
      Lamp(-50, 46, [Phase(-9, Light.red)]),
      Officer(-46, -48, left: [At(0, 90)], right: [At(0, 90)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.4, -70), At(0, 0), At(9, 0)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-9, 0), At(.8, 0), At(4, 215)]),
    ],
  ),
  'gorevli_indir': Film(
    about: 'Trafik görevlisi iki kolunu yana açarak mavi aracın yönünü kapattı, sonra kollarını indirdi.',
    after: 'Mavi araç beklemeyi sürdürüyor, kolların gösterdiği yöndeki araçlar geçmeye devam ediyor.',
    intro: 2.6,
    length: 5,
    stage: [
      Cross(),
      Officer(-46, -48, left: [At(-1.2, 90), At(-.4, 8)], right: [At(-1.2, 90), At(-.4, 8)]),
    ],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-9, 0), At(9, 0)]),
      Trip('Kırmızı', kirmizi, Arm.west, [At(-2.6, 0), At(-.4, 215)]),
      Trip('Yeşil', yesil, Arm.east, [At(-.6, -98), At(0, -60), At(3, 215)]),
      Trip('Sarı', sari, Arm.west, [At(.4, -98), At(4, 215)]),
    ],
  ),
  'sola_yaya': Film(
    about: 'Işıksız kavşakta mavi araç sola dönüyor. Gireceği yolun yaya geçidinde bir yaya var.',
    after: 'Mavi araç yaya geçidinden önce duruyor, yaya geçince dönüşünü tamamlıyor.',
    intro: 1.8,
    length: 5.6,
    stage: [Cross(zebras: {Arm.west})],
    cast: [
      Trip('Mavi', mavi, Arm.south, [At(-1.8, -90), At(0, 10), At(1.4, 66), At(3.8, 66), At(6, 222)],
          turn: Turn.left, blinks: [Blink(Side.left, -99, 5)]),
      Mover('Yaya', turuncu, [P(-1, -41, 42), P(3.6, -41, -36), P(4.4, -41, -46)], kind: Kind.person),
    ],
  ),
};
