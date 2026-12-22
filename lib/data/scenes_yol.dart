import 'scenes_model.dart';

/// Düz yol sahneleri: sollama, şerit değiştirme, takip mesafesi, karşılaşma, otoyol, gece.

const _yol = Road([-135, 0, 135, 0]);
const _kesik = Line([-135, 0, 135, 0], dash: true);
const _duz = Line([-135, 0, 135, 0], w: 2);
const _agac1 = Prop(Thing.tree, -108, -62);
const _agac2 = Prop(Thing.tree, 96, -70);
const _agac3 = Prop(Thing.tree, -84, 70);
const _agac4 = Prop(Thing.tree, 112, 62);
const _agac5 = Prop(Thing.tree, 18, -78);

/// Aynı yöne giden üç şerit: soldan sağa y = -26, 0, 26.
const _ucSerit = [
  Road([-135, 0, 135, 0], w: 78),
  Line([-135, -36.5, 135, -36.5]),
  Line([-135, 36.5, 135, 36.5]),
  Line([-135, -13, 135, -13], dash: true),
  Line([-135, 13, 135, 13], dash: true),
  Prop(Thing.tree, -100, -68),
  Prop(Thing.tree, 72, -74),
  Prop(Thing.tree, -30, 74),
  Prop(Thing.tree, 116, 70),
];

/// Tek aracın sığdığı dar kesim (x = -52 ile 52 arası).
const _darYol = [
  Box(0, 0, 100, 210, 0xFF6FA9C9, r: 0, under: true),
  Road([-135, 0, -48, 0]),
  Road([48, 0, 135, 0]),
  Road([-52, 0, 52, 0], w: 27),
  Line([-135, 0, -60, 0], dash: true),
  Line([60, 0, 135, 0], dash: true),
  Prop(Thing.tree, -112, -62),
  Prop(Thing.tree, 112, 66),
];

/// Öndeki yavaş araç ve onu sollayan mavi aracın hazır yolları.
const _yavas = [P(-2, -6, 13), P(5, 48, 13)];
const _sollar = [P(-2, -150, 13), P(0, -66, 13), P(1.6, 6, -13), P(2.5, 54, -13), P(3.7, 108, 13), P(4.1, 124, 13)];
const _izler = [P(-2, -140, 13), P(0, -52, 13), P(1, -42, 13), P(5, -8, 13)];
const _sollaSinyal = [Blink(Side.left, .05, 1.7), Blink(Side.right, 2.3, 3.8)];

const yolSahneleri = <String, RoadScene>{
  // --- Sollama ---
  'sol_kesikli': Film(
    about: 'İki yönlü yolda orta çizgi kesikli, karşı şerit boş ve görüş açık. Mavi aracın önünde yavaş bir traktör var.',
    after: 'Mavi araç sola sinyal verip karşı şeride geçiyor, traktörü solluyor ve sağa sinyalle şeridine dönüyor.',
    intro: 2,
    length: 4,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Traktör', yesil, _yavas, kind: Kind.tractor),
      Mover('Mavi', mavi, _sollar, blinks: _sollaSinyal),
    ],
  ),
  'sol_devamli': Film(
    about: 'İki yönlü yolda orta çizgi devamlı. Mavi aracın önünde yavaş bir traktör var, karşı şerit boş görünüyor.',
    after: 'Mavi araç şeridinde kalıyor ve traktörü güvenli mesafeden izliyor.',
    intro: 2,
    length: 4.5,
    stage: [_yol, _duz, _agac1, _agac2, _agac3, _agac4, Say('Takibe devam', -10, -46, .8)],
    cast: [
      Mover('Traktör', yesil, _yavas, kind: Kind.tractor),
      Mover('Mavi', mavi, _izler),
    ],
  ),
  'sol_cift': Film(
    about: 'Yolun ortasında yan yana iki çizgi var. Mavi aracın tarafındaki çizgi kesikli, karşı taraftaki devamlı. '
        'Karşı şerit boş, önde yavaş bir traktör var.',
    after: 'Mavi araç kendi tarafındaki kesikli çizgiye göre davranıyor, traktörü sollayıp şeridine dönüyor.',
    intro: 2,
    length: 4,
    stage: [
      _yol,
      Line([-135, -2, 135, -2], w: 1.8),
      Line([-135, 2, 135, 2], dash: true, w: 1.8),
      _agac1,
      _agac2,
      _agac3,
      _agac4,
    ],
    cast: [
      Mover('Traktör', yesil, _yavas, kind: Kind.tractor),
      Mover('Mavi', mavi, _sollar, blinks: _sollaSinyal),
    ],
  ),
  'sol_tepe': Film(
    about: 'Yol bir tepe üstüne çıkıyor, tepenin arkası görünmüyor. Mavi aracın önünde yavaş bir kamyon var.',
    after: 'Tepenin ardından kırmızı bir araç çıkıyor. Mavi araç şeridinde kaldığı için güvende.',
    intro: 2,
    length: 4.5,
    stage: [
      _yol,
      _kesik,
      Slope(-42, 0, 200, 186, 90),
      Slope(93, 0, 200, 84, 270),
      _agac1,
      _agac3,
      Fog(102, 0, 66, 200, .3),
      Say('Tepe üstü', 40, -72, -9),
    ],
    cast: [
      Mover('Kamyon', gri, [P(-2, -18, 13), P(0, 0, 13), P(4.5, 36, 13)], kind: Kind.truck),
      Mover('Mavi', mavi, [P(-2, -150, 13), P(0, -82, 13), P(1.2, -66, 13), P(4.5, -36, 13)]),
      Mover('Kırmızı', kirmizi, [P(0, 175, -13), P(1, 110, -13), P(3.8, -155, -13)]),
    ],
  ),
  'sol_viraj': Film(
    about: 'Yol sola kıvrılıyor, dönemecin ilerisi görünmüyor. Mavi aracın önünde yavaş bir traktör var.',
    after: 'Dönemeçten kırmızı bir araç çıkıyor. Mavi araç şeridinden ayrılmadığı için güvenle karşılaşıyorlar.',
    intro: 2,
    length: 4.5,
    stage: [
      Road([-135, 30, 60, 30, 60, -100]),
      Line([-135, 30, 60, 30, 60, -100], dash: true),
      Box(-46, -52, 130, 82, 0xFF6B8F58, r: 30, tall: true),
      Prop(Thing.tree, -80, -60),
      Prop(Thing.tree, -30, -52),
      Prop(Thing.tree, -56, -34),
      Prop(Thing.tree, 108, 30),
      Fog(60, -70, 64, 62, .3),
    ],
    cast: [
      Mover('Traktör', yesil, [P(-2, -44, 34), P(0, -10, 22), P(2.4, 21, 7), P(4.8, 48, -16)], kind: Kind.tractor),
      Mover('Mavi', mavi, [P(-2, -160, 43), P(0, -78, 40), P(1.6, -58, 37), P(4.8, -22, 27)]),
      Mover('Kırmızı', kirmizi, [
        P(0, 47, -130),
        P(1, 46, -86),
        P(1.8, 36, -49),
        P(2.6, 2, -12),
        P(3.4, -55, 10),
        P(4.5, -155, 17),
      ]),
    ],
  ),
  'sol_karsi': Film(
    about: 'Orta çizgi kesikli. Mavi araç öndeki traktörü sollamak istiyor, karşı şeritten kırmızı bir araç geliyor.',
    after: 'Mavi araç kırmızı aracın geçmesini bekliyor. Karşı şerit boşalınca traktörü solluyor.',
    intro: 2,
    length: 6.2,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Traktör', yesil, [P(-2, -6, 13), P(6.5, 36, 13)], kind: Kind.tractor),
      Mover('Kırmızı', kirmizi, [P(-2, 190, -13), P(0, 108, -13), P(2.2, -155, -13)]),
      Mover('Mavi', mavi,
          [P(-2, -145, 13), P(0, -62, 13), P(2, -52, 13), P(3.7, 14, -13), P(4.7, 64, -13), P(5.9, 112, 13), P(6.3, 127, 13)],
          blinks: [Blink(Side.left, 1.4, 3.8), Blink(Side.right, 4.5, 6)]),
    ],
  ),
  'sol_arkadan': Film(
    about: 'Mavi araç öndeki traktörü sollamak istiyor. Arkadan gelen kırmızı araç sol şeride geçmiş, '
        'mavi aracı sollamaya başlamış.',
    after: 'Mavi araç şeridinde bekliyor, kırmızı araç geçtikten sonra sinyal verip solluyor.',
    intro: 2,
    length: 6.4,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Traktör', yesil, [P(-2, 0, 13), P(6.5, 38, 13)], kind: Kind.tractor),
      Mover('Kırmızı', kirmizi,
          [P(-2, -215, 13), P(0, -106, -13), P(1.4, 0, -13), P(2.4, 82, -13), P(3.3, 150, 13)],
          blinks: [Blink(Side.left, -2, .2), Blink(Side.right, 2.2, 3.3)]),
      Mover('Mavi', mavi,
          [P(-2, -110, 13), P(0, -54, 13), P(2.2, -44, 13), P(3.9, 22, -13), P(4.9, 68, -13), P(6.1, 114, 13), P(6.5, 128, 13)],
          blinks: [Blink(Side.left, 1.8, 4), Blink(Side.right, 4.7, 6.2)]),
    ],
  ),
  'sol_onde': Film(
    about: 'Kamyonun arkasındaki kırmızı araç, kamyonu sollamak için sola sinyal veriyor. '
        'Mavi araç kırmızı aracın arkasında.',
    after: 'Kırmızı araç kamyonu solluyor. Mavi araç bu sırada şeridinde kalıyor.',
    intro: 2,
    length: 4.6,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Kamyon', gri, [P(-2, 36, 13), P(4.6, 76, 13)], kind: Kind.truck),
      Mover('Kırmızı', kirmizi, [P(-2, -80, 13), P(0, -34, 13), P(.5, -28, 13), P(2.1, 42, -13), P(3.4, 150, -13)],
          blinks: [Blink(Side.left, -1, 2.2)]),
      Mover('Mavi', mavi, [P(-2, -150, 13), P(0, -82, 13), P(1, -72, 13), P(4.6, -26, 13)]),
    ],
  ),
  'sol_sagdan': Film(
    about: 'Gidiş yönünde iki şerit var. Soldaki şeritte kırmızı araç sola dönmek için sinyal vermiş, karşıdan '
        'geleni bekliyor. Mavi araç onun arkasında, sağdaki şerit boş.',
    after: 'Mavi araç sağdaki boş şeride geçip kırmızı aracın sağından ilerliyor.',
    intro: 2,
    length: 3.1,
    stage: [
      Road([44, -20, 44, -100], w: 46),
      Road([-135, 13, 135, 13], w: 78),
      Line([-135, 0, 14, 0], w: 2),
      Line([74, 0, 135, 0], w: 2),
      Line([-135, 26, 135, 26], dash: true),
      Line([44, -34, 44, -100], dash: true),
      _agac1,
      Prop(Thing.tree, 104, -64),
      Prop(Thing.tree, -84, 78),
    ],
    cast: [
      Mover('Kırmızı', kirmizi,
          [P(-2, -40, 12), P(-.5, 14, 12), P(2.4, 14, 12), P(3.2, 32, 6), P(4, 54, -20), P(5.2, 57, -130)],
          blinks: [Blink(Side.left, -2, 4.2)]),
      Mover('Yeşil', yesil, [P(-2, 220, -13), P(0, 130, -13), P(2.6, -155, -13)]),
      Mover('Mavi', mavi, [P(-2, -160, 13), P(0, -58, 13), P(.5, -50, 13), P(1.9, 14, 39), P(3.6, 155, 39)],
          blinks: [Blink(Side.right, .1, 2)]),
    ],
  ),
  'sol_gecilen': Film(
    about: 'İki yönlü yolda kırmızı araç, önündeki mavi aracı sollamak için sola sinyal veriyor.',
    after: 'Mavi araç yolun sağına yaklaşıyor, hızını artırmıyor. Kırmızı araç solundan geçip şeridine dönüyor.',
    intro: 2,
    length: 4.8,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Mavi', mavi, [P(-2, -40, 13), P(0, -10, 13), P(1.2, 6, 17.5), P(4.8, 48, 17.5)]),
      Mover('Kırmızı', kirmizi,
          [P(-2, -150, 13), P(0, -76, 13), P(1.4, -10, -13), P(2.8, 74, -13), P(3.9, 142, 13), P(4.4, 172, 13)],
          blinks: [Blink(Side.left, -1, 1.5), Blink(Side.right, 2.7, 4)]),
    ],
  ),
  'sol_donus': Film(
    about: 'Mavi araç karşı şeritte, sağındaki kamyonu geçiyor. Kendi şeridine dönmek istiyor.',
    after: 'Mavi araç, kamyon aynada görününceye kadar ilerliyor; sonra sağa sinyal verip şeridine dönüyor.',
    intro: 2,
    length: 3.3,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac5, Say('Kamyon aynada', 60, -46, 1.2)],
    cast: [
      Mover('Kamyon', gri, [P(-2, -36, 13), P(4.4, -4, 13)], kind: Kind.truck),
      Mover('Mavi', mavi, [P(-2, -95, -13), P(0, -26, -13), P(1.7, 45, -13), P(3, 104, 13), P(3.4, 122, 13)],
          blinks: [Blink(Side.right, 1.2, 3.1)]),
    ],
  ),
  'sol_kopru': Film(
    about: 'Gidiş ve geliş için birer şeridi olan iki yönlü köprü. Mavi aracın önünde yavaş bir kamyon var.',
    after: 'Mavi araç köprü boyunca kamyonun arkasında kalıyor.',
    intro: 2,
    length: 4.5,
    stage: [
      Box(20, 0, 170, 210, 0xFF6FA9C9, r: 0, under: true),
      _yol,
      _kesik,
      Line([-68, -29, 108, -29], w: 4),
      Line([-68, 29, 108, 29], w: 4),
      Prop(Thing.tree, -112, -62),
      Prop(Thing.tree, -100, 66),
      Say('Köprü', 20, -50, -9),
    ],
    cast: [
      Mover('Kamyon', gri, [P(-2, 0, 13), P(4.6, 60, 13)], kind: Kind.truck),
      Mover('Mavi', mavi, [P(-2, -140, 13), P(0, -62, 13), P(1, -50, 13), P(4.6, -12, 13)]),
      Mover('Kırmızı', kirmizi, [P(-.5, 175, -13), P(3.2, -155, -13)]),
    ],
  ),

  // --- Şerit değiştirme ---
  'serit_kornokta': Film(
    about: 'Üç şeritli yolda mavi araç ortadaki şeritte, sol şeride geçmek istiyor. Kırmızı araç sol şeritte, '
        'mavi aracın biraz gerisinde. Mavi aracın iki yanında sürücünün aynada göremediği alanlar boyanmış.',
    after: 'Mavi araç kırmızı araç geçinceye kadar şeridinde kalıyor, sonra sinyal verip sol şeride geçiyor.',
    intro: 2,
    length: 4.1,
    stage: _ucSerit,
    cast: [
      Mover('Mavi', mavi, [P(-2, -80, 0), P(0, -16, 0), P(2, 22, 0), P(3.8, 96, -26), P(4.8, 145, -26)],
          cone: true, blinks: [Blink(Side.left, 1.4, 4)]),
      Mover('Kırmızı', kirmizi, [P(-2, -125, -26), P(0, -46, -26), P(1.4, 40, -26), P(2.8, 160, -26)]),
    ],
  ),
  'serit_sinyal': Film(
    about: 'Mavi araç üç şeritli yolun sağ şeridinde, ortadaki şeride geçmek istiyor.',
    after: 'Sürücü önce aynaları ve kör noktayı kontrol ediyor, sonra sinyal veriyor, en son şerit değiştiriyor.',
    intro: 1.6,
    length: 5,
    stage: [
      ..._ucSerit,
      Say('1. Ayna ve kör nokta', 0, -56, .1, 1.3),
      Say('2. Sinyal', 0, -56, 1.3, 2.5),
      Say('3. Şerit değiştir', 0, -56, 2.5),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -140, 26), P(0, -88, 26), P(2.5, -14, 26), P(4.3, 60, 0), P(5, 90, 0)],
          blinks: [Blink(Side.left, 1.3, 4.4)]),
    ],
  ),
  'serit_zincir': Film(
    about: 'Mavi araç üç şeritli yolun en sağ şeridinde. Sürücü en soldaki şeride geçmek istiyor.',
    after: 'Mavi araç önce ortadaki şeride yerleşiyor, orada ilerliyor, yeniden kontrol edip sol şeride geçiyor.',
    intro: 1.4,
    length: 5.7,
    stage: _ucSerit,
    cast: [
      Mover(
          'Mavi',
          mavi,
          [
            P(-1.4, -150, 26),
            P(0, -108, 26),
            P(.6, -92, 26),
            P(2.1, -32, 0),
            P(3.6, 24, 0),
            P(5.2, 90, -26),
            P(6, 125, -26),
          ],
          blinks: [Blink(Side.left, .1, 2.2), Blink(Side.left, 3.1, 5.3)]),
    ],
  ),
  'serit_biten': Film(
    about: 'Mavi aracın bulunduğu sağ şerit yol çalışması nedeniyle ileride kapanıyor. '
        'Yandaki şeritte kırmızı araç geliyor.',
    after: 'Mavi araç yavaşlayıp kırmızı araca yol veriyor, sonra sinyalle yan şeride geçiyor.',
    intro: 2,
    length: 4.9,
    stage: [
      _yol,
      Line([-135, 0, 135, 0], dash: true),
      Arrow(-100, -13, 90),
      Arrow(-100, 13, 90),
      Prop(Thing.cone, 30, 22),
      Prop(Thing.cone, 42, 15),
      Prop(Thing.cone, 54, 8),
      Prop(Thing.cone, 72, 4),
      Prop(Thing.cone, 92, 4),
      Prop(Thing.cone, 112, 4),
      Box(92, 16, 44, 12, 0xFF8A6A48),
      Post('T-15', -30, 48),
      _agac1,
      _agac2,
    ],
    cast: [
      Mover('Mavi', mavi, [P(-2, -125, 13), P(0, -62, 13), P(1.6, -38, 13), P(2.2, -34, 13), P(4, 30, -13), P(5.4, 150, -13)],
          blinks: [Blink(Side.left, .2, 4.2)]),
      Mover('Kırmızı', kirmizi, [P(-2, -190, -13), P(0, -92, -13), P(1.6, 20, -13), P(3, 150, -13)]),
    ],
  ),
  'serit_kavsak': Film(
    about: 'Yerleşim yerinde mavi araç kavşağa çok yaklaşmış, 30 metreden az kalmış. '
        'Bulunduğu şerit düz gidiyor, sürücü son anda soldaki şeride geçmek istiyor.',
    after: 'Mavi araç şerit değiştirmeden kendi şeridinden kavşağı geçiyor.',
    intro: 1.6,
    length: 2.7,
    stage: [
      Road([92, -100, 92, 100], w: 46),
      _yol,
      Line([-135, 0, -10, 0], dash: true),
      Line([-10, 0, 62, 0], w: 2),
      Line([62, -24, 62, 24], w: 2.8),
      Line([92, -100, 92, -30], dash: true),
      Line([92, 30, 92, 100], dash: true),
      Arrow(30, -13, 90),
      Arrow(48, 13, 90),
      _agac1,
      _agac3,
      Ruler('30 m', -10, -40, 62, -40),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -120, 13), P(0, 4, 13), P(1.8, 70, 13), P(3.6, 160, 13)]),
    ],
  ),

  // --- Geçiş üstünlüğü, düz yolda ---
  'ust_yolver': Film(
    about: 'İki yönlü yolda mavi aracın arkasından sireni ve tepe lambası çalışan ambulans yaklaşıyor. '
        'Karşı yönden kırmızı araç geliyor.',
    after: 'Mavi ve kırmızı araçlar kendi yönlerinin sağına yanaşıp duruyor. Ambulans aralarından geçiyor.',
    intro: 2,
    length: 5.4,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4],
    cast: [
      Mover('Mavi', mavi, [P(-2, -78, 13), P(0, -14, 13), P(1, 12, 18.7), P(1.6, 22, 18.7), P(4, 22, 18.7), P(5.4, 60, 13)],
          blinks: [Blink(Side.right, .2, 2)]),
      Mover('Kırmızı', kirmizi, [P(-2, 190, -13), P(0, 112, -13), P(1, 78, -18.7), P(1.6, 66, -18.7), P(4.2, 66, -18.7), P(5.4, 34, -13)],
          blinks: [Blink(Side.right, .3, 2)]),
      Mover('Ambulans', beyaz, [P(-1, -165, 13), P(0, -100, 13), P(1.7, -32, 0), P(3.6, 170, 0)], kind: Kind.ambulance),
    ],
  ),

  // --- Takip mesafesi ---
  'takip_88': Film(
    about: 'Mavi araç kırmızı aracı izliyor. Yol kenarında bir direk var. Mavi aracın sürücüsü, öndeki araç direğin '
        'yanından geçince "seksen sekiz, seksen dokuz" diye saymaya hazırlanıyor.',
    after: 'Kırmızı araç direği geçiyor, sürücü iki saniye sayıyor. Mavi araç sayma bitince direğe ulaşıyor.',
    intro: 1.4,
    length: 4.4,
    stage: [
      _yol,
      _kesik,
      Prop(Thing.pole, 24, 36),
      _agac1,
      _agac2,
      _agac3,
      Say('Seksen sekiz', -40, -48, 1, 2),
      Say('Seksen dokuz', -40, -48, 2, 3),
      Tick(24, 58, true, 3),
    ],
    cast: [
      Mover('Kırmızı', kirmizi, [P(-1.4, -76, 13), P(4.4, 185, 13)]),
      Mover('Mavi', mavi, [P(-1.4, -166, 13), P(4.4, 95, 13)]),
    ],
  ),
  'takip_hiz': Film(
    about: 'Mavi araç saatte 90 kilometre hızla kırmızı aracı izliyor.',
    after: 'İki araç arasında 45 metre bırakılıyor: hızın yarısı kadar metre.',
    intro: 1.8,
    length: 4,
    stage: [
      _yol,
      _kesik,
      _agac1,
      _agac2,
      _agac3,
      _agac4,
      Say('90 km/sa', -70, -46, -9),
      Ruler('45 m', -55, 38, 25, 38, follow: 0),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.8, -110, 13), P(0, -68, 13), P(4.4, 14, 13)]),
      Mover('Kırmızı', kirmizi, [P(-1.8, -4, 13), P(0, 38, 13), P(4.4, 120, 13)]),
    ],
  ),
  'takip_yagmur': Film(
    about: 'Yağmur yağıyor, yol ıslak. Mavi araç kırmızı aracı izliyor.',
    after: 'Mavi araç aradaki mesafeyi açıyor. Kırmızı araç fren yapınca mavi araç da rahatça durabiliyor.',
    intro: 1.6,
    length: 5,
    rain: true,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4, Say('Mesafe açılıyor', -20, -46, .3, 2.4)],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -110, 13), P(0, -50, 13), P(2.2, -26, 13), P(4.2, 20, 13), P(5, 20, 13)]),
      Mover('Kırmızı', kirmizi, [P(-1.6, -56, 13), P(0, 0, 13), P(2.2, 78, 13), P(3.2, 96, 13), P(5, 96, 13)]),
    ],
  ),
  'takip_tanker': Film(
    about: 'Yerleşim yeri dışında tehlikeli madde taşıyan bir tanker, önündeki kırmızı aracı izliyor.',
    after: 'Tanker ile kırmızı araç arasında en az 50 metre bırakılıyor.',
    intro: 1.8,
    length: 4,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4, Ruler('En az 50 m', -48, 38, 36, 38, follow: 0)],
    cast: [
      Mover('Tanker', turuncu, [P(-1.8, -100, 13), P(0, -62, 13), P(4.4, 10, 13)], kind: Kind.tanker),
      Mover('Kırmızı', kirmizi, [P(-1.8, 10, 13), P(0, 48, 13), P(4.4, 120, 13)]),
    ],
  ),

  // --- Dar yolda ve eğimde karşılaşma ---
  'dar_engel': Film(
    about: 'İki yönlü yolda mavi aracın şeridi yol çalışması nedeniyle kapalı. Karşı şeritten kırmızı araç geliyor.',
    after: 'Mavi araç engelden önce duruyor, kırmızı araç geçince engelin solundan ilerliyor.',
    intro: 2,
    length: 5.5,
    stage: [
      _yol,
      _kesik,
      Box(36, 15, 40, 13, 0xFF8A6A48),
      Prop(Thing.cone, 6, 20),
      Prop(Thing.cone, 10, 9),
      Prop(Thing.cone, 36, 4),
      Prop(Thing.cone, 62, 9),
      Post('T-15', -56, 48),
      _agac1,
      _agac2,
    ],
    cast: [
      Mover('Mavi', mavi,
          [P(-2, -140, 13), P(0, -80, 13), P(1.3, -48, 13), P(2.6, -48, 13), P(4.1, 16, -13), P(4.9, 66, -13), P(6, 145, 13)],
          blinks: [Blink(Side.left, 1.6, 4.2), Blink(Side.right, 4.7, 6)]),
      Mover('Kırmızı', kirmizi, [P(-2, 215, -13), P(0, 116, -13), P(2.4, -155, -13)]),
    ],
  ),
  'dar_levha': Film(
    about: 'Yol, tek aracın geçebileceği kadar daralıyor. Mavi aracın önünde kırmızı kenarlı, içinde biri kırmızı '
        'biri siyah iki ok bulunan yuvarlak levha var. Karşıdan kırmızı araç geliyor.',
    after: 'Mavi araç dar kesimden önce duruyor, kırmızı araç geçtikten sonra ilerliyor.',
    intro: 2,
    length: 6,
    stage: [..._darYol, Post('TT-3', -70, 48, size: 34)],
    cast: [
      Mover('Mavi', mavi, [P(-2, -165, 13), P(0, -110, 13), P(1.2, -82, 13), P(3.4, -82, 13), P(4.4, -30, 0), P(6, 100, 13)]),
      Mover('Kırmızı', kirmizi, [P(-2, 205, -13), P(0, 116, -13), P(1.1, 40, 0), P(1.9, -30, 0), P(2.8, -96, -13), P(3.6, -155, -13)]),
    ],
  ),
  'dar_oncelik': Film(
    about: 'Yol, tek aracın geçebileceği kadar daralıyor. Mavi aracın önünde mavi zeminli, içinde beyaz ve kırmızı '
        'iki ok bulunan kare levha var. Karşıdan kırmızı araç geliyor.',
    after: 'Mavi araç dar kesimden önce geçiyor. Kırmızı araç karşı tarafta bekliyor.',
    intro: 2,
    length: 3.1,
    stage: [..._darYol, Post('B-37', -70, 48, size: 32)],
    cast: [
      Mover('Mavi', mavi, [P(-2, -205, 13), P(0, -112, 13), P(1.2, -40, 0), P(2, 30, 0), P(2.9, 96, 13), P(3.7, 155, 13)]),
      Mover('Kırmızı', kirmizi, [P(-2, 165, -13), P(0, 108, -13), P(1.2, 82, -13), P(3.4, 82, -13), P(4.4, 30, 0), P(6, -100, -13)]),
    ],
  ),
  'dar_kamyon': Film(
    about: 'Levha bulunmayan dar bir yol kesiminin iki ucundan mavi otomobil ile bir kamyon aynı anda yaklaşıyor.',
    after: 'Kamyon bekliyor, mavi otomobil dar kesimden önce geçiyor.',
    intro: 2,
    length: 3,
    stage: _darYol,
    cast: [
      Mover('Mavi', mavi, [P(-2, -165, 13), P(0, -86, 13), P(1, -34, 0), P(1.9, 36, 0), P(2.8, 100, 13), P(3.6, 155, 13)]),
      Mover('Kamyon', turuncu, [P(-2, 150, -13), P(0, 96, -13), P(1, 84, -13), P(3.2, 84, -13), P(4.4, 34, 0), P(6.4, -90, -13)],
          kind: Kind.truck),
    ],
  ),
  'dar_minibus': Film(
    about: 'Levha bulunmayan dar bir yol kesiminin iki ucundan sarı minibüs ile bir otobüs aynı anda yaklaşıyor.',
    after: 'Otobüs bekliyor, minibüs dar kesimden önce geçiyor.',
    intro: 2,
    length: 6,
    stage: _darYol,
    cast: [
      Mover('Otobüs', mavi, [P(-2, -145, 13), P(0, -96, 13), P(1, -84, 13), P(3.2, -84, 13), P(4.4, -34, 0), P(6.4, 90, 13)],
          kind: Kind.bus),
      Mover('Minibüs', sari, [P(-2, 165, -13), P(0, 86, -13), P(1, 34, 0), P(1.9, -36, 0), P(2.8, -104, -13), P(3.6, -160, -13)],
          kind: Kind.van),
    ],
  ),
  'egim_inen': Film(
    about: 'Dar ve dik bir yokuşta mavi araç yukarı çıkıyor, kırmızı araç aşağı iniyor. Sığınma cebi yok. '
        'Çıkan aracın geçmesi güç.',
    after: 'İnen kırmızı araç sağ kenara yanaşıp duruyor. Çıkan mavi araç yanından geçiyor.',
    intro: 2,
    length: 4.1,
    stage: [
      Road([-135, 0, 135, 0], w: 38),
      Slope(0, 0, 200, 270, 90),
      _agac1,
      _agac3,
      _agac5,
      Say('Yokuş yukarı', 78, 66, -9),
      Arrow(78, 84, 90),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-2, -145, 4), P(0, -74, 4), P(1.4, -30, 9.5), P(2.6, 30, 10), P(4.8, 155, 5)]),
      Mover('Kırmızı', kirmizi, [P(-2, 150, -4), P(0, 84, -4), P(1, 58, -11), P(1.6, 46, -11), P(3.6, 46, -11), P(5, -10, -4)],
          blinks: [Blink(Side.right, .2, 1.8)]),
    ],
  ),
  'egim_cep': Film(
    about: 'Dar ve dik bir yokuşta mavi araç yukarı çıkıyor, kırmızı araç aşağı iniyor. '
        'İnen aracın sağında bir sığınma cebi var.',
    after: 'İnen kırmızı araç sığınma cebine girip bekliyor. Çıkan mavi araç geçiyor.',
    intro: 2,
    length: 4.1,
    stage: [
      Road([4, -14, 74, -14], w: 38),
      Road([-135, 0, 135, 0], w: 30),
      Line([0, -14, 78, -14], dash: true),
      Slope(0, 0, 200, 270, 90),
      _agac1,
      _agac3,
      Say('Yokuş yukarı', 78, 66, -9),
      Arrow(78, 84, 90),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-2, -150, 2), P(0, -84, 2), P(1.6, -46, 2), P(2.6, 0, 3), P(4.6, 155, 3)]),
      Mover('Kırmızı', kirmizi, [P(-2, 170, -2), P(0, 104, -2), P(1.4, 46, -23), P(1.9, 34, -23), P(3.8, 34, -23), P(5.6, -40, -2)],
          blinks: [Blink(Side.right, .1, 1.8), Blink(Side.left, 3.6, 5.4)]),
    ],
  ),

  // --- Otoyol ---
  'oto_katil': Film(
    about: 'Mavi araç katılım yolundan otoyolun hızlanma şeridine giriyor. Otoyolun sağ şeridinde kırmızı araç geliyor.',
    after: 'Mavi araç hızlanma şeridinde hızlanıyor, kırmızı araç geçince sinyalle otoyola katılıyor.',
    intro: 2,
    length: 3,
    stage: [
      Road([-150, 100, -90, 26, -20, 26], w: 25),
      Road([-34, 26, 92, 26], w: 26),
      Road([80, 26, 104, 24, 120, 8], w: 18, curb: false),
      Road([-135, -13, 135, -13]),
      Line([-135, -36.5, 135, -36.5]),
      Line([-135, -13, 135, -13], dash: true),
      Line([-135, 12, -44, 12]),
      Line([-34, 13, 104, 13], dash: true),
      _agac2,
      Prop(Thing.tree, -118, 44),
      Prop(Thing.tree, 30, 72),
      Post('B-18', -20, 60, size: 28),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-2, -138, 84), P(-1, -96, 50), P(0, -44, 28), P(1.5, 20, 26), P(2.8, 98, 0), P(3.6, 165, 0)],
          blinks: [Blink(Side.left, .2, 3)]),
      Mover('Kırmızı', kirmizi, [P(-2, -200, 0), P(0, -56, 0), P(1.4, 58, 0), P(2.4, 160, 0)]),
    ],
  ),
  'oto_cikis': Film(
    about: 'Mavi araç otoyolun sağ şeridinde ilerliyor, ilerideki çıkıştan ayrılacak. '
        'Çıkıştan önce sağda yavaşlama şeridi başlıyor.',
    after: 'Mavi araç sinyalle yavaşlama şeridine geçiyor, hızını burada azaltıp otoyoldan çıkıyor.',
    intro: 1.6,
    length: 4.9,
    stage: [
      Road([-92, 26, 34, 26], w: 26),
      Road([20, 26, 90, 26, 150, 100], w: 25),
      Road([-135, -13, 135, -13]),
      Line([-135, -36.5, 135, -36.5]),
      Line([-135, -13, 135, -13], dash: true),
      Line([-104, 13, 44, 13], dash: true),
      Line([44, 12, 135, 12]),
      _agac1,
      _agac2,
      Prop(Thing.tree, -60, 74),
      Say('Yavaşlama şeridi', -30, 54, .6, 3),
    ],
    cast: [
      Mover('Mavi', mavi, [P(-1.6, -190, 0), P(0, -112, 0), P(1.5, -36, 26), P(3, 28, 27), P(4.2, 82, 48), P(5, 118, 78)],
          blinks: [Blink(Side.right, -.4, 4.2)]),
      Mover('Kırmızı', kirmizi, [P(-1.6, -120, -26), P(0, -20, -26), P(2, 160, -26)]),
    ],
  ),
  'oto_emniyet': Film(
    about: 'Otoyolda trafik sıkışmış. Mavi araç kuyrukta bekliyor. En sağda, devamlı çizgiyle ayrılmış emniyet şeridi boş.',
    after: 'Mavi araç kuyrukta kalıyor. Emniyet şeridinden sireni çalışan bir ambulans geçiyor.',
    length: 4.5,
    stage: [
      Road([-135, 0, 135, 0], w: 78),
      Line([-135, -36.5, 135, -36.5]),
      Line([-135, -13, 135, -13], dash: true),
      Line([-135, 13, 135, 13], w: 2.4),
      Prop(Thing.tree, -100, -68),
      Prop(Thing.tree, 72, -74),
      Prop(Thing.tree, -30, 74),
      Say('Emniyet şeridi', 66, 56, -9),
    ],
    cast: [
      Mover('Yeşil', yesil, [P(-9, -88, -26), P(9, -88, -26)]),
      Mover('Kamyon', gri, [P(-9, 6, -26), P(9, 6, -26)], kind: Kind.truck),
      Mover('Sarı', sari, [P(-9, 58, -26), P(9, 58, -26)]),
      Mover('Kırmızı', kirmizi, [P(-9, 32, 0), P(9, 32, 0)]),
      Mover('Beyaz', beyaz, [P(-9, 78, 0), P(9, 78, 0)]),
      Mover('Mavi', mavi, [P(-9, -12, 0), P(9, -12, 0)]),
      Mover('Ambulans', beyaz, [P(.4, -165, 26), P(4, 175, 26)], kind: Kind.ambulance),
    ],
  ),

  // --- Gece ---
  'gece_karsi': Film(
    about: 'Gece, yerleşim yeri dışında mavi araç uzağı gösteren farlarıyla ilerliyor. Karşıdan kırmızı araç geliyor.',
    after: 'Mavi araç yakını gösteren farlarına geçiyor, araçlar güvenle karşılaşıyor.',
    intro: 2,
    length: 4,
    night: true,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4, Say('Kısa far', -30, 46, .4)],
    cast: [
      Mover('Mavi', mavi, [P(-2, -150, 13), P(0, -90, 13), P(4, 62, 13)], beam: [At(-9, 2), At(.4, 1)]),
      Mover('Kırmızı', kirmizi, [P(-2, 215, -13), P(0, 118, -13), P(4, -110, -13)], beam: [At(-9, 1)]),
    ],
  ),
  'gece_takip': Film(
    about: 'Gece mavi araç, uzağı gösteren farları yanarken önündeki kırmızı araca yetişiyor.',
    after: 'Mavi araç yakını gösteren farlarına geçip kırmızı aracı güvenli mesafeden izliyor.',
    intro: 2,
    length: 4,
    night: true,
    stage: [_yol, _kesik, _agac1, _agac2, _agac3, _agac4, Say('Kısa far', -30, 46, .4)],
    cast: [
      Mover('Kırmızı', kirmizi, [P(-2, 10, 13), P(0, 40, 13), P(4, 100, 13)], beam: [At(-9, 1)]),
      Mover('Mavi', mavi, [P(-2, -150, 13), P(0, -52, 13), P(1, -36, 13), P(4, 10, 13)], beam: [At(-9, 2), At(.4, 1)]),
    ],
  ),
};
