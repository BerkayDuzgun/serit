import 'scenes_model.dart';

/// Yaya ve okul geçidi, demir yolu geçidi, park ve duraklama, mülkten çıkış ve U dönüşü sahneleri.

const _yol = Road([-135, 0, 135, 0]);
const _kesik = Line([-135, 0, 135, 0], dash: true);
const _agac1 = Prop(Thing.tree, -108, -62);
const _agac2 = Prop(Thing.tree, 96, -70);
const _agac3 = Prop(Thing.tree, -84, 72);
const _agac4 = Prop(Thing.tree, 112, 62);

/// Yolun iki yanında kaldırım ve üst yanda binalar.
const _sokak = [
  Box(0, 38, 280, 18, 0xFFC3C9D0, r: 0),
  Box(0, -38, 280, 18, 0xFFC3C9D0, r: 0),
  _yol,
  _kesik,
  Box(-88, -78, 70, 48, 0xFFB98A62, tall: true),
  Box(0, -78, 64, 48, 0xFF8FA3B8, tall: true),
  Box(86, -78, 74, 48, 0xFFC2A56B, tall: true),
];

const gecitSahneleri = <String, RoadScene>{
  // --- Yaya geçidi ---
  'yaya_bekleyen': Film(
    about: 'Işıksız yaya geçidinin kenarında bir yaya karşıya geçmek üzere bekliyor. Mavi araç geçide yaklaşıyor.',
    after: 'Mavi araç geçitten önce duruyor. Yaya karşıya geçtikten sonra araç ilerliyor.',
    intro: 1.8,
    length: 5.5,
    stage: [
      _yol,
      Line([-135, 0, 24, 0], dash: true),
      Line([56, 0, 135, 0], dash: true),
      Zebra(40, 0),
      Post('B-14a', 14, 46),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Yaya', turuncu, [P(-1.8, 40, 50), P(-.6, 40, 36), P(1.2, 40, 36), P(4, 40, -38), P(4.8, 40, -50)],
          kind: Kind.person),
      Mover('Mavi', mavi, [P(-1.8, -140, 13), P(0, -60, 13), P(1.5, 8, 13), P(4.2, 8, 13), P(6, 160, 13)]),
    ],
  ),
  'yaya_yan': Film(
    about: 'Aynı yöne giden iki şeritli yolda sağ şeritteki kamyon yaya geçidinden önce durmuş. '
        'Mavi araç sol şeritten geçide yaklaşıyor.',
    after: 'Kamyonun önünden bir yaya çıkıyor. Mavi araç da geçitten önce durup yayayı bekliyor.',
    intro: 1.8,
    length: 5.5,
    stage: [
      _yol,
      Line([-135, 0, 24, 0], dash: true),
      Line([56, 0, 135, 0], dash: true),
      Arrow(100, -13, 90),
      Arrow(100, 13, 90),
      Zebra(40, 0),
      Post('B-14a', 40, 58),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Yaya', turuncu, [P(-.4, 40, 38), P(3.6, 40, -38), P(4.4, 40, -50)], kind: Kind.person),
      Mover('Kamyon', gri, [P(-9, 8, 13), P(4.2, 8, 13), P(6.4, 120, 13)], kind: Kind.truck),
      Mover('Mavi', mavi, [P(-1.8, -160, -13), P(0, -72, -13), P(1.5, 8, -13), P(4, 8, -13), P(6, 160, -13)]),
    ],
  ),
  'yaya_baston': Film(
    about: 'Beyaz baston taşıyan bir yaya, yaya geçidi olmayan bir yerde yolun içinde. Mavi araç yaklaşıyor.',
    after: 'Mavi araç yavaşlayıp duruyor ve yayanın karşıya güvenle geçmesini bekliyor.',
    intro: 1.8,
    length: 5.7,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Yaya', turuncu, [P(-1.8, 48, 36), P(4.4, 48, -38), P(5.4, 48, -50)], kind: Kind.blind),
      Mover('Mavi', mavi, [P(-1.8, -140, 13), P(0, -60, 13), P(1.6, 0, 13), P(4.2, 0, 13), P(6.2, 160, 13)]),
    ],
  ),
  'yaya_sollama': Film(
    about: 'Mavi aracın önünde yavaş bir traktör var, ikisi de yaya geçidine yaklaşıyor. Karşı şerit boş.',
    after: 'Traktör yaya geçidinde duruyor, geçitten bir yaya geçiyor. Mavi araç sollamadan arkada bekliyor.',
    intro: 1.8,
    length: 6,
    stage: [
      _yol,
      Line([-135, 0, 38, 0], dash: true),
      Line([72, 0, 135, 0], dash: true),
      Zebra(55, 0),
      Post('B-14a', 28, 46),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Yaya', turuncu, [P(0, 55, -48), P(.8, 55, -36), P(3.6, 55, 38), P(4.4, 55, 50)], kind: Kind.person),
      Mover('Traktör', yesil, [P(-1.8, -30, 13), P(0, 0, 13), P(1.4, 22, 13), P(3.8, 22, 13), P(6.2, 92, 13)],
          kind: Kind.tractor),
      Mover('Mavi', mavi, [P(-1.8, -150, 13), P(0, -62, 13), P(1.7, -22, 13), P(4, -22, 13), P(6.2, 26, 13)]),
    ],
  ),
  'yaya_otobus': Film(
    about: 'Durakta duran bir otobüsten yolcular iniyor. Mavi araç otobüsün yanından geçmek üzere yaklaşıyor.',
    after: 'Otobüsün önünden bir çocuk yola çıkıyor. Yavaşlamış olan mavi araç güvenle duruyor.',
    intro: 1.8,
    length: 5.6,
    stage: [
      Road([-20, 40, 88, 40], w: 30),
      _yol,
      _kesik,
      Post('B-22', 104, 52),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Otobüs', yesil, [P(-9, 50, 38), P(9, 50, 38)], kind: Kind.bus),
      Mover('Çocuk', sari, [P(.6, 76, 62), P(1.4, 76, 38), P(4.4, 76, -38), P(5.2, 76, -50)], kind: Kind.child),
      Mover('Mavi', mavi, [P(-1.8, -150, 13), P(0, -58, 13), P(1.6, 0, 13), P(2.8, 34, 13), P(4.4, 34, 13), P(6, 150, 13)]),
    ],
  ),

  // --- Okul ---
  'okul_gecit': Film(
    about: 'Okul geçidi levhası bulunan ışıksız geçitte iki öğrenci karşıya geçmeye başlıyor. Mavi araç yaklaşıyor.',
    after: 'Mavi araç geçitten önce duruyor, öğrenciler karşı kaldırıma ulaşınca ilerliyor.',
    intro: 1.8,
    length: 5.7,
    stage: [
      Box(56, -76, 110, 44, 0xFFC26A4A, tall: true, text: 'OKUL'),
      _yol,
      Line([-135, 0, 24, 0], dash: true),
      Line([56, 0, 135, 0], dash: true),
      Zebra(40, 0, w: 24),
      Post('B-14b', 10, 46),
      _agac1,
      _agac3,
    ],
    cast: [
      Mover('Öğrenci', turuncu, [P(-1.4, 35, 54), P(-.2, 35, 32), P(3.4, 35, -38), P(4, 35, -47)], kind: Kind.child),
      Mover('Öğrenci', yesil, [P(-1, 46, 58), P(.2, 46, 34), P(3.9, 46, -38), P(4.5, 46, -47)], kind: Kind.child),
      Mover('Mavi', mavi, [P(-1.8, -150, 13), P(0, -64, 13), P(1.4, 4, 13), P(4.3, 4, 13), P(6.2, 160, 13)]),
    ],
  ),
  'okul_tasit': Film(
    about: 'Okul taşıtı yolun sağında durmuş, arkasındaki DUR ışığı yanıyor. Mavi araç arkadan, kırmızı araç '
        'karşı yönden yaklaşıyor.',
    after: 'İki araç da duruyor. Öğrenci karşıya geçip DUR ışığı sönünce yeniden hareket ediyorlar.',
    intro: 1.8,
    length: 6.4,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Okul taşıtı', sari, [P(-9, 18, 15), P(9, 18, 15)], kind: Kind.schoolBus, lamp: [At(-9, 1), At(4.4, 0)]),
      Mover('Öğrenci', turuncu, [P(.4, 46, 34), P(1.2, 46, 26), P(3.8, 46, -36), P(4.6, 46, -48)], kind: Kind.child),
      Mover('Mavi', mavi, [P(-1.8, -160, 13), P(0, -98, 13), P(1.2, -58, 13), P(6.4, -58, 13)]),
      Mover('Kırmızı', kirmizi, [P(-1.8, 200, -13), P(0, 122, -13), P(1.2, 80, -13), P(4.7, 80, -13), P(6.6, -130, -13)]),
    ],
  ),

  // --- Demir yolu geçidi ---
  'demir_bariyer': Film(
    about: 'Mavi araç demir yolu geçidine yaklaşıyor. Kırmızı ışıklar yanıp sönüyor, bariyerler inmeye başlıyor.',
    after: 'Mavi araç bariyerden önce duruyor. Tren geçip bariyerler kalkınca ilerliyor.',
    intro: 1.8,
    length: 6.6,
    stage: [
      _yol,
      Line([-135, 0, 12, 0], w: 2),
      Line([68, 0, 135, 0], w: 2),
      Rail(40, -100, 40, 100),
      Line([14, 2, 14, 25], w: 2.8),
      Gate(20, 34, 0, -34, [At(-.3, 0), At(1, 1), At(4.4, 1), At(5.2, 0)]),
      Gate(60, -34, 0, 34, [At(-.3, 0), At(1, 1), At(4.4, 1), At(5.2, 0)]),
      Lamp(4, 50, [Phase(-1.2, Light.flashRed), Phase(4.8, Light.off)], rail: true),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Tren', kirmizi, [P(1.2, 40, -130), P(4, 40, 260)], kind: Kind.train),
      Mover('Mavi', mavi, [P(-1.8, -150, 13), P(0, -68, 13), P(1.5, -6, 13), P(5.2, -6, 13), P(7, 160, 13)]),
    ],
  ),
  'demir_kontrolsuz': Film(
    about: 'Mavi araç, ışığı ve bariyeri olmayan bir demir yolu geçidine yaklaşıyor.',
    after: 'Mavi araç geçitten önce duruyor. Yaklaşan tren geçiyor; araç yolun boş olduğunu görünce ilerliyor.',
    intro: 1.8,
    length: 6.5,
    stage: [
      _yol,
      Line([-135, 0, 12, 0], w: 2),
      Line([68, 0, 135, 0], w: 2),
      Rail(40, -100, 40, 100),
      Line([14, 2, 14, 25], w: 2.8),
      Post('T-27a', -6, 50, size: 34),
      _agac1,
      _agac2,
      _agac3,
    ],
    cast: [
      Mover('Tren', gri, [P(1.4, 40, -130), P(4.4, 40, 260)], kind: Kind.train),
      Mover('Mavi', mavi, [P(-1.8, -150, 13), P(0, -68, 13), P(1.5, -6, 13), P(5, -6, 13), P(7, 160, 13)]),
    ],
  ),
  'demir_isik': Film(
    about: 'Çift hatlı demir yolu geçidinde bir tren geçti. Bariyerler hâlâ kapalı, kırmızı ışıklar yanıp sönüyor. '
        'Mavi araç geçidin önünde bekliyor.',
    after: 'Öteki hattan ikinci bir tren geçiyor. Mavi araç, ışıklar sönüp bariyerler kalkınca ilerliyor.',
    intro: 2.4,
    length: 6.2,
    stage: [
      _yol,
      Line([-135, 0, 0, 0], w: 2),
      Line([86, 0, 135, 0], w: 2),
      Rail(26, -100, 26, 100),
      Rail(58, -100, 58, 100),
      Line([2, 2, 2, 25], w: 2.8),
      Gate(6, 34, 0, -34, [At(-9, 1), At(4, 1), At(4.8, 0)]),
      Gate(78, -34, 0, 34, [At(-9, 1), At(4, 1), At(4.8, 0)]),
      Lamp(-8, 50, [Phase(-9, Light.flashRed), Phase(4.4, Light.off)], rail: true),
      _agac1,
      _agac3,
    ],
    cast: [
      Mover('Tren', kirmizi, [P(-2.6, 26, -100), P(-.2, 26, 260)], kind: Kind.train),
      Mover('İkinci tren', yesil, [P(1, 58, 130), P(3.8, 58, -260)], kind: Kind.train),
      Mover('Mavi', mavi, [P(-9, -18, 13), P(4.9, -18, 13), P(6.6, 160, 13)]),
    ],
  ),

  // --- Duraklama ve park ---
  'park_musluk': Film(
    about: 'Yol kenarında bir yangın musluğu var. Mavi araç buraya park etmek istiyor.',
    after: 'Musluğun iki yanında beş metrelik bölüm boş bırakılıyor. Mavi araç bu bölümün dışına park ediyor.',
    intro: 1.6,
    length: 4,
    stage: [
      ..._sokak,
      Prop(Thing.hydrant, 34, 35),
      Ruler('5 m', -12, 58, 33, 58),
      Ruler('5 m', 35, 58, 80, 58),
      Tick(-50, 40, true, 2.4),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -165, 13), P(0, -112, 13), P(1.7, -62, 18), P(2.3, -50, 18)], blinks: [Blink(Side.right, -.8, 2.4)]),
      Mover('Yeşil', yesil, [P(-9, 108, 18)]),
    ],
  ),
  'park_durak': Film(
    about: 'Yol kenarında otobüs durağı levhası var. Mavi araç durağın yakınına park etmek istiyor.',
    after: 'Levhanın iki yanında on beşer metre boş bırakılıyor. Mavi araç uzağa park ediyor, otobüs durağa yanaşıyor.',
    intro: 1.4,
    length: 5.2,
    stage: [
      ..._sokak,
      Post('B-22', 0, 42),
      Ruler('15 m', -72, 78, -2, 78),
      Ruler('15 m', 2, 78, 72, 78),
      Tick(104, 42, true, 2.8),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.4, -130, 13), P(0, -74, 13), P(1.4, 20, 13), P(2.4, 90, 18), P(2.9, 104, 18)],
          blinks: [Blink(Side.right, 1.2, 2.8)]),
      Mover('Otobüs', yesil, [P(1.4, -160, 13), P(3.8, -8, 17), P(4.6, 12, 17), P(5.2, 12, 17)],
          kind: Kind.bus, blinks: [Blink(Side.right, 2.8, 4.6)]),
    ],
  ),
  'park_kavsak': Film(
    about: 'Yerleşim yerinde mavi araç, kavşağa yakın bir yere park etmek istiyor.',
    after: 'Kavşağa beş metre kalıncaya kadarki bölüm boş bırakılıyor. Mavi araç bu bölümden önce park ediyor.',
    intro: 1.6,
    length: 4,
    stage: [
      Road([84, -100, 84, 100], w: 46),
      _yol,
      Line([-135, 0, 54, 0], dash: true),
      Line([84, -100, 84, -32], dash: true),
      Line([84, 32, 84, 100], dash: true),
      Line([56, 2, 56, 24], w: 2.8),
      _agac1,
      _agac3,
      Ruler('5 m', 14, 44, 59, 44),
      Tick(-24, 42, true, 2.4),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -160, 13), P(0, -94, 13), P(1.7, -38, 18), P(2.3, -24, 18)], blinks: [Blink(Side.right, -.8, 2.4)]),
    ],
  ),
  'park_yan': Film(
    about: 'Yol kenarında gri bir araç park etmiş. Mavi aracın sürücüsü onun yanında durup yolcu indirmek istiyor.',
    after: 'Mavi araç park etmiş aracın yanında durmuyor, ilerideki boş yere yanaşıyor.',
    intro: 1.6,
    length: 4.2,
    stage: [..._sokak, Tick(92, 42, true, 2.9)],
    cast: [
      Mover('Gri', gri, [P(-9, -6, 18.5)]),
      Mover('Mavi', mavi, [P(-1.6, -165, 12), P(0, -88, 12), P(.6, -58, 6), P(1.2, -10, -4), P(1.9, 40, 6), P(2.7, 80, 18), P(3.2, 92, 18)],
          blinks: [Blink(Side.right, 1.4, 3)]),
    ],
  ),
  'park_paralel': Film(
    about: 'Yol kenarında park etmiş iki aracın arasında boş yer var. Mavi araç buraya paralel park edecek.',
    after: 'Mavi araç öndeki aracın hizasında duruyor, geri geri giderek arkasını boşluğa sokuyor ve doğruluyor.',
    intro: 1.8,
    length: 4.6,
    stage: [..._sokak, Tick(6, 42, true, 3.6)],
    cast: [
      Mover('Gri', gri, [P(-9, -46, 18.5)]),
      Mover('Yeşil', yesil, [P(-9, 58, 18.5)]),
      Mover('Mavi', mavi, [P(-1.8, -110, 6), P(-.6, -20, 0), P(0, 14, -1), P(.8, 56, -2), P(1.2, 56, -2), P(2.4, 27, 7), P(3.5, 6, 18.5)],
          aim: [At(1.2, 90), At(2.4, 56), At(3.5, 90)], blinks: [Blink(Side.right, -.8, 3.6)]),
    ],
  ),
  'park_cikis': Film(
    about: 'Yol kenarında park etmiş mavi araç yola çıkmak istiyor. Arkadan kırmızı araç geliyor.',
    after: 'Mavi araç sinyal verip bekliyor. Kırmızı araç geçtikten sonra yola çıkıyor.',
    intro: 1.6,
    length: 4.8,
    stage: _sokak,
    cast: [
      Mover('Yeşil', yesil, [P(-9, -70, 18.5)]),
      Mover('Gri', gri, [P(-9, 40, 18.5)]),
      Mover('Mavi', mavi, [P(-9, -18, 18.5), P(2.5, -18, 18.5), P(3.6, 24, -5), P(4.3, 72, 4), P(5.2, 150, 12)],
          aim: [At(2.4, 90), At(3, 58), At(3.8, 90), At(4.2, 97), At(5, 91)],
          blinks: [Blink(Side.left, .2, 4)]),
      Mover('Kırmızı', kirmizi, [P(-1.6, -210, 6), P(0, -104, 6), P(.8, -45, 0), P(1.6, 24, -2), P(2.2, 80, 6), P(3, 160, 12)]),
    ],
  ),
  'park_engelli': Film(
    about: 'Park alanında biri engelli işaretiyle ayrılmış iki boş yer var. Engelli kartı bulunmayan mavi aracın '
        'sürücüsü park etmek istiyor.',
    after: 'Mavi araç engelliler için ayrılmış yeri boş bırakıp öteki boş yere giriyor.',
    intro: 1.6,
    length: 4,
    stage: [
      Road([-135, -22, 135, -22], w: 50),
      Box(0, 28, 200, 52, 0xFF4A535F),
      Box(-14, 28, 34, 48, 0xFF1F5FBF, r: 2, text: 'Engelli'),
      Line([-68, 4, -68, 52]),
      Line([-32, 4, -32, 52]),
      Line([4, 4, 4, 52]),
      Line([40, 4, 40, 52]),
      Line([76, 4, 76, 52]),
      Line([-135, -22, 135, -22], dash: true),
      _agac3,
      _agac4,
      Prop(Thing.tree, 20, -78),
      Tick(58, 66, true, 3),
    ],
    cast: [
      Mover('Yeşil', yesil, [P(-9, -50, 30)], face: 0),
      Mover('Sarı', sari, [P(-9, 22, 30)], face: 0),
      Mover('Mavi', mavi, [P(-1.6, -165, -10), P(0, -78, -10), P(1.4, 16, -11), P(2.1, 50, -2), P(2.6, 58, 14), P(3.2, 58, 30)],
          blinks: [Blink(Side.right, .6, 2.8)]),
    ],
  ),
  'park_garaj': Film(
    about: 'Yol kenarında bir garajın giriş çıkışı var. Mavi araç kısa süreliğine de olsa bu girişin önüne park etmek istiyor.',
    after: 'Mavi araç garaj girişini boş bırakıp ileriye park ediyor. Garajdan kırmızı araç rahatça çıkıyor.',
    intro: 1.6,
    length: 5.6,
    stage: [
      ..._sokak,
      Box(-10, 60, 28, 62, 0xFF59636F, r: 0),
      Box(-10, 88, 64, 26, 0xFF8FA3B8, tall: true, text: 'GARAJ'),
      Tick(84, 42, true, 2.6),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -165, 13), P(0, -86, 13), P(1.2, 10, 13), P(2.2, 72, 18.5), P(2.7, 84, 18.5)],
          blinks: [Blink(Side.right, .9, 2.6)]),
      Mover('Kırmızı', kirmizi, [P(2, -10, 62), P(3.2, -10, 42), P(4, 0, 18), P(4.6, 34, 5), P(5.6, 130, 2)],
          face: 0, blinks: [Blink(Side.right, 2, 4.4)]),
    ],
  ),
  'indirme': Film(
    about: 'Mavi araç yolun sağına yanaşıp durmuş. Bir yolcu inecek. Soldan araçlar geçiyor.',
    after: 'Yolcu aracın sağ kapısından kaldırıma iniyor.',
    intro: 1.8,
    length: 4,
    stage: _sokak,
    cast: [
      Mover('Mavi', mavi, [P(-1.8, -90, 13), P(-.8, -14, 18.5), P(-.3, 0, 18.5), P(9, 0, 18.5)], blinks: [Blink(Side.right, -1.8, 0)]),
      Mover('Yolcu', turuncu, [P(.7, -2, 30), P(1.6, -2, 38), P(3.6, -62, 40)], kind: Kind.person, appear: .7),
      Mover('Kırmızı', kirmizi, [P(0, -170, -1), P(3, 170, -1)]),
    ],
  ),

  // --- Mülkten çıkış ve U dönüşü ---
  'mulk': Film(
    about: 'Mavi araç bir otoparktan yola çıkmak istiyor. Kaldırımda bir yaya yürüyor, yolda soldan kırmızı araç geliyor.',
    after: 'Mavi araç önce yayayı, sonra kırmızı aracı bekliyor; yol boşalınca sağa dönüp yola katılıyor.',
    intro: 1.6,
    length: 5.5,
    stage: [
      ..._sokak,
      Box(20, 74, 30, 54, 0xFF59636F, r: 0),
      Box(-50, 78, 88, 40, 0xFF59636F, text: 'OTOPARK'),
    ],
    cast: [
      Mover('Yaya', turuncu, [P(-1.6, 100, 38), P(3.2, -40, 38), P(6, -120, 38)], kind: Kind.person),
      Mover('Kırmızı', kirmizi, [P(-1, -170, 13), P(0, -112, 13), P(3, 165, 13)]),
      Mover('Mavi', mavi, [P(-1.6, 20, 92), P(-.4, 20, 66), P(3.1, 20, 66), P(4, 24, 36), P(4.6, 44, 17), P(6, 160, 13)],
          face: 0, blinks: [Blink(Side.right, -1, 5)]),
    ],
  ),
  'u_levha': Film(
    about: 'Bölünmüş yolda ilk açıklığın yanında U dönüşünü yasaklayan levha, ilerideki açıklığın yanında U dönüşü '
        'yeri levhası var. Mavi araç geriye dönmek istiyor.',
    after: 'Mavi araç ilk açıklığı geçiyor, U dönüşüne izin verilen açıklıktan geri dönüyor.',
    intro: 1.6,
    length: 6,
    stage: [
      Road([-32, -20, -32, 20], w: 34),
      Road([78, -20, 78, 20], w: 40),
      Road([-135, -26, 135, -26], w: 34),
      Road([-135, 26, 135, 26], w: 34),
      Post('TT-26c', -72, 62, size: 30),
      Post('B-53a', 40, 62, size: 30),
      _agac1,
      _agac2,
    ],
    cast: [
      Mover(
          'Mavi',
          mavi,
          [
            P(-1.6, -165, 24),
            P(0, -92, 24),
            P(1.8, 20, 22),
            P(2.8, 66, 16),
            P(3.5, 84, 0),
            P(4.2, 66, -18),
            P(5, 16, -24),
            P(6, -70, -26),
          ],
          blinks: [Blink(Side.left, 1.4, 4.4)]),
    ],
  ),
};
