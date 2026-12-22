import 'bank.dart' show signDistractors;
import 'models.dart';

SignGroup signGroupOf(String id) => trafficSigns.firstWhere((s) => s.id == id).group;

/// Kimlikler Karayolları Genel Müdürlüğü'nün levha kodlarıdır; görseller assets/levhalar içindedir.
const trafficSigns = <TrafficSign>[
  // Geçiş önceliği
  TrafficSign('TT-1', 'Yol ver', SignGroup.oncelik,
      'Yavaşla, gerekirse dur ve çıktığın yoldaki araçlara geçiş hakkını ver.'),
  TrafficSign('TT-2', 'Dur', SignGroup.oncelik,
      'Yol boş görünse bile tam durulur, yol kontrol edilir ve geçiş hakkı olan araçlar geçtikten sonra hareket edilir.'),
  TrafficSign('TT-3', 'Karşıdan gelene yol ver', SignGroup.oncelik,
      'Daralan yolda geçiş önceliği karşıdan gelendedir. Kırmızı ok senin yönünü gösterir ve beklemen gerektiğini bildirir.'),

  // Yasaklama ve kısıtlama
  TrafficSign('TT-4', 'Girişi olmayan yol', SignGroup.tanzim,
      'Bu yönden taşıtlarla girilmez. Yol genellikle karşı yönden tek yönlüdür.'),
  TrafficSign('TT-5', 'Taşıt trafiğine kapalı yol', SignGroup.tanzim, 'Yol her iki yönden bütün taşıtlara kapalıdır.'),
  TrafficSign('TT-6', 'Motosiklet hariç motorlu taşıt giremez', SignGroup.tanzim,
      'Motosikletler dışındaki motorlu taşıtlar bu yola giremez.'),
  TrafficSign('TT-7', 'Motosiklet giremez', SignGroup.tanzim, 'Yol motosiklet trafiğine kapalıdır.'),
  TrafficSign('TT-8', 'Bisiklet giremez', SignGroup.tanzim,
      'Yol bisikletlere kapalıdır. Mavi zeminli bisiklet levhası ise bisiklet yolunu gösterir.'),
  TrafficSign('TT-9', 'Motorlu bisiklet giremez', SignGroup.tanzim, 'Yol motorlu bisiklet (moped) trafiğine kapalıdır.'),
  TrafficSign('TT-10a', 'Kamyon giremez', SignGroup.tanzim, 'Yol kamyon trafiğine kapalıdır.'),
  TrafficSign('TT-10b', 'Otobüs giremez', SignGroup.tanzim, 'Yol otobüs trafiğine kapalıdır.'),
  TrafficSign('TT-11', 'Treyler giremez', SignGroup.tanzim, 'Yol, römork çeken taşıtlara kapalıdır.'),
  TrafficSign('TT-12', 'Yaya giremez', SignGroup.tanzim,
      'Yol yaya trafiğine kapalıdır. Üçgen levhadaki yaya ise geçit uyarısıdır.'),
  TrafficSign('TT-13', 'At arabası giremez', SignGroup.tanzim, 'Yol at arabalarına kapalıdır.'),
  TrafficSign('TT-14', 'El arabası giremez', SignGroup.tanzim, 'Yol el arabalarına kapalıdır.'),
  TrafficSign('TT-15', 'Traktör giremez', SignGroup.tanzim, 'Yol traktör trafiğine kapalıdır.'),
  TrafficSign('TT-16a', 'Patlayıcı ve parlayıcı madde taşıyan taşıt giremez', SignGroup.tanzim,
      'Belirli miktardan fazla patlayıcı veya parlayıcı madde taşıyan taşıtlar bu yola giremez.'),
  TrafficSign('TT-16b', 'Tehlikeli madde taşıyan taşıt giremez', SignGroup.tanzim,
      'Turuncu plaka, tehlikeli madde taşıyan aracı simgeler. Bu araçlar yola giremez.'),
  TrafficSign('TT-17', 'Su kirletici madde taşıyan taşıt giremez', SignGroup.tanzim,
      'Belirli miktardan fazla su kirletici madde taşıyan taşıtlar bu yola giremez.'),
  TrafficSign('TT-18', 'Motorlu taşıt giremez', SignGroup.tanzim,
      'Motosiklet dahil bütün motorlu taşıtların girişi yasaktır.'),
  TrafficSign('TT-19', 'Motorlu taşıtlar ve at arabaları giremez', SignGroup.tanzim,
      'Üzerinde gösterilen taşıtların tamamına yol kapalıdır.'),
  TrafficSign('TT-20', 'Genişliği 2,30 metreden fazla olan taşıt giremez', SignGroup.tanzim,
      'Yanlardaki siyah üçgenler genişliği anlatır. Yükü dahil levhadaki değerden geniş olan taşıtlar giremez.'),
  TrafficSign('TT-21', 'Yüksekliği 3,50 metreden fazla olan taşıt giremez', SignGroup.tanzim,
      'Üst ve alttaki siyah üçgenler yüksekliği anlatır. Köprü ve tünel öncesinde sık görülür.'),
  TrafficSign('TT-22', 'Uzunluğu 10 metreden fazla olan taşıt giremez', SignGroup.tanzim,
      'Taşıtın altındaki ok, uzunluk sınırını gösterir.'),
  TrafficSign('TT-23', 'Dingil başına 6 tondan fazla yük düşen taşıt giremez', SignGroup.tanzim,
      'Aks (dingil) simgesi, sınırın toplam ağırlık değil tek dingile binen yük olduğunu gösterir.'),
  TrafficSign('TT-24', 'Yüklü ağırlığı 7 tondan fazla olan taşıt giremez', SignGroup.tanzim,
      'Yalnızca ton değeri yazıyorsa taşıtın toplam ağırlığı sınırlanmıştır.'),
  TrafficSign('TT-25', 'Öndeki taşıt 70 metreden daha yakın takip edilemez', SignGroup.tanzim,
      'İki taşıt arasında en az levhada yazan mesafe bırakılır.'),
  TrafficSign('TT-26a', 'Sağa dönülmez', SignGroup.tanzim, 'Bu kavşakta sağa dönüş yasaktır.'),
  TrafficSign('TT-26b', 'Sola dönülmez', SignGroup.tanzim, 'Bu kavşakta sola dönüş yasaktır.'),
  TrafficSign('TT-26c', 'U dönüşü yapılmaz', SignGroup.tanzim, 'Geriye (U) dönüş yasaktır.'),
  TrafficSign('TT-27', 'Öndeki taşıtı geçmek yasaktır', SignGroup.tanzim,
      'Yasak, yasağın sonunu bildiren levhaya veya kavşağa kadar sürer.'),
  TrafficSign('TT-28', 'Kamyonlar için öndeki taşıtı geçmek yasaktır', SignGroup.tanzim,
      'Kırmızı çizilen taşıt kamyondur; geçme yasağı kamyonları bağlar.'),
  TrafficSign('TT-29-50', 'Azami hız sınırlaması (50 km/saat)', SignGroup.tanzim,
      'Levhada yazan hız aşılamaz. Kırmızı kenar en yüksek hızı bildirir.'),
  TrafficSign('TT-29b', 'Azami hız bölgesi başlangıcı (30 km/saat)', SignGroup.tanzim,
      'Sınır, bölge sonu levhasına kadar bütün yollarda geçerlidir.'),
  TrafficSign('TT-30', 'Sesli ikaz cihazlarının kullanımı yasaktır', SignGroup.tanzim,
      'Hastane çevresi gibi sessizlik gereken yerlerde korna çalınmaz.'),
  TrafficSign('TT-31', 'Gümrük, durmadan geçmek yasaktır', SignGroup.tanzim, 'Gümrük kontrolü için durmak zorunludur.'),
  TrafficSign('TT-32', 'Bütün yasaklama ve kısıtlamaların sonu', SignGroup.tanzim,
      'Daha önce levhalarla konmuş yasaklama ve kısıtlamalar sona ermiştir. Genel kurallar geçerlidir.'),
  TrafficSign('TT-33-50', 'Hız sınırlaması sonu (50 km/saat)', SignGroup.tanzim,
      'Levhayla konmuş hız sınırı biter; yolun genel hız sınırı geçerli olur.'),
  TrafficSign('TT-33b', 'Azami hız bölgesi sonu (30 km/saat)', SignGroup.tanzim, 'Hız sınırlı bölge sona ermiştir.'),
  TrafficSign('TT-34a', 'Geçme yasağı sonu', SignGroup.tanzim, 'Öndeki taşıtı geçme yasağı sona ermiştir.'),
  TrafficSign('TT-34b', 'Kamyonlar için geçme yasağı sonu', SignGroup.tanzim,
      'Kamyonlara konan geçme yasağı sona ermiştir.'),

  // Mecburiyet
  TrafficSign('TT-35a', 'Sağa mecburi yön', SignGroup.mecburi,
      'Levhanın bulunduğu yerden yalnızca sağa gidilebilir.'),
  TrafficSign('TT-35b', 'Sola mecburi yön', SignGroup.mecburi, 'Levhanın bulunduğu yerden yalnızca sola gidilebilir.'),
  TrafficSign('TT-35c', 'İleri mecburi yön', SignGroup.mecburi, 'Yalnızca düz gidilebilir, dönüş yapılamaz.'),
  TrafficSign('TT-35d', 'İleri ve sağa mecburi yön', SignGroup.mecburi, 'Düz gidilebilir veya sağa dönülebilir; sola dönülemez.'),
  TrafficSign('TT-35e', 'İleri ve sola mecburi yön', SignGroup.mecburi, 'Düz gidilebilir veya sola dönülebilir; sağa dönülemez.'),
  TrafficSign('TT-35f', 'Sağa ve sola mecburi yön', SignGroup.mecburi, 'Sağa veya sola dönülür; düz gidilemez.'),
  TrafficSign('TT-35g', 'İleride sağa mecburi yön', SignGroup.mecburi, 'İlerideki kavşakta yalnızca sağa dönülebilir.'),
  TrafficSign('TT-35h', 'İleride sola mecburi yön', SignGroup.mecburi, 'İlerideki kavşakta yalnızca sola dönülebilir.'),
  TrafficSign('TT-36a', 'Sağdan gidiniz', SignGroup.mecburi, 'Ada veya engelin sağından geçilir.'),
  TrafficSign('TT-36b', 'Soldan gidiniz', SignGroup.mecburi, 'Ada veya engelin solundan geçilir.'),
  TrafficSign('TT-36c', 'Her iki yandan gidiniz', SignGroup.mecburi, 'Engelin sağından da solundan da geçilebilir.'),
  TrafficSign('TT-37', 'Ada etrafında dönünüz', SignGroup.mecburi,
      'Dönel kavşakta ada, okların yönünde dolaşılır. Üçgen içindeki benzer simge ise dönel kavşağa yaklaşıldığını bildirir.'),
  TrafficSign('TT-38a', 'Mecburi bisiklet yolu', SignGroup.mecburi, 'Yolu yalnızca bisikletliler kullanır; bisikletliler de bu yolu kullanmak zorundadır.'),
  TrafficSign('TT-38b', 'Mecburi bisiklet yolu sonu', SignGroup.mecburi, 'Bisikletlilere ayrılan yol sona ermiştir.'),
  TrafficSign('TT-39a', 'Mecburi yaya yolu', SignGroup.mecburi, 'Yalnızca yayaların kullanacağı yoldur, taşıt giremez.'),
  TrafficSign('TT-39b', 'Mecburi yaya yolu sonu', SignGroup.mecburi, 'Yayalara ayrılan yol sona ermiştir.'),
  TrafficSign('TT-40a', 'Mecburi atlı yolu', SignGroup.mecburi, 'Yalnızca atlıların kullanacağı yoldur.'),
  TrafficSign('TT-40b', 'Mecburi atlı yolu sonu', SignGroup.mecburi, 'Atlılara ayrılan yol sona ermiştir.'),
  TrafficSign('TT-41a-30', 'Mecburi asgari hız (30 km/saat)', SignGroup.mecburi,
      'Mavi zemin en düşük hızı bildirir. Güvenlik gerektirmedikçe bu hızın altında gidilmez.'),
  TrafficSign('TT-41b-30', 'Mecburi asgari hız sonu (30 km/saat)', SignGroup.mecburi, 'En düşük hız zorunluluğu sona ermiştir.'),
  TrafficSign('TT-42a', 'Zincir takmak mecburidir', SignGroup.mecburi,
      'Karlı ve buzlu yolda ilerlemek için zincir takılmalıdır.'),
  TrafficSign('TT-42b', 'Zincir takma mecburiyeti sonu', SignGroup.mecburi, 'Zincir artık çıkarılabilir.'),
  TrafficSign('TT-43a', 'Tehlikeli madde taşıyan taşıtlar için mecburi yön (sola)', SignGroup.mecburi,
      'Turuncu plakalı taşıtlar gösterilen yöne gitmek zorundadır.'),
  TrafficSign('TT-44a', 'Yaya ve bisikletlilerin birlikte kullanabileceği yol', SignGroup.mecburi,
      'Araya çizgi konmamıştır; yol ortak kullanılır.'),
  TrafficSign('TT-44b', 'Yaya ve bisikletlilerin birlikte kullandığı yolun sonu', SignGroup.mecburi,
      'Ortak kullanılan yol sona ermiştir.'),
  TrafficSign('TT-45a', 'Yaya ve bisikletliler için ayrılmış yol', SignGroup.mecburi,
      'Ortadaki çizgi, yayaların ve bisikletlilerin kendi bölümünü kullanacağını gösterir.'),
  TrafficSign('TT-45b', 'Yaya ve bisikletliler için ayrılmış yolun sonu', SignGroup.mecburi,
      'Bölünmüş yaya ve bisiklet yolu sona ermiştir.'),

  // Tehlike uyarı
  TrafficSign('T-1a', 'Sağa tehlikeli viraj', SignGroup.tehlike,
      'Yavaşla, sağ şeritte kal ve virajda öndeki aracı geçme.'),
  TrafficSign('T-1b', 'Sola tehlikeli viraj', SignGroup.tehlike,
      'Viraja girmeden önce yavaşla ve virajda öndeki aracı geçme.'),
  TrafficSign('T-2a', 'Sağa tehlikeli devamlı virajlar', SignGroup.tehlike,
      'Art arda gelen virajların ilki sağadır.'),
  TrafficSign('T-2b', 'Sola tehlikeli devamlı virajlar', SignGroup.tehlike,
      'Art arda gelen virajların ilki soladır.'),
  TrafficSign('T-3a', 'Tehlikeli eğim (iniş)', SignGroup.tehlike,
      'Dik iniş başlıyor. Küçük vitese geç ve motor freninden yararlan.'),
  TrafficSign('T-3b', 'Tehlikeli eğim (çıkış)', SignGroup.tehlike,
      'Dik çıkış başlıyor. Uygun vitese zamanında geç.'),
  TrafficSign('T-4a', 'Her iki taraftan daralan kaplama', SignGroup.tehlike,
      'Yol iki yandan daralır. Hızını azalt, karşıdan geleni gözle.'),
  TrafficSign('T-4b', 'Sağdan daralan kaplama', SignGroup.tehlike,
      'Yol sağ taraftan daralır. Hızını azalt.'),
  TrafficSign('T-4c', 'Soldan daralan kaplama', SignGroup.tehlike,
      'Yol sol taraftan daralır. Hızını azalt.'),
  TrafficSign('T-5', 'Açılan köprü', SignGroup.tehlike,
      'İleride açılıp kapanan bir köprü var. Durmaya hazır ol.'),
  TrafficSign('T-6', 'Deniz veya nehir kıyısında biten yol', SignGroup.tehlike,
      'Yol suyun kenarında biter. Özellikle gece ve siste çok yavaş ilerle.'),
  TrafficSign('T-7', 'Kasisli yol', SignGroup.tehlike,
      'Yolda çukur veya tümsekler var. Yavaşla.'),
  TrafficSign('T-8', 'Kaygan yol', SignGroup.tehlike,
      'Ani fren, ani gaz ve sert direksiyon hareketinden kaçın.'),
  TrafficSign('T-9', 'Gevşek malzemeli zemin', SignGroup.tehlike,
      'Tekerleklerden taş sıçrayabilir. Yavaşla ve takip mesafesini artır.'),
  TrafficSign('T-10', 'Gevşek şev', SignGroup.tehlike,
      'Yamaçtan taş veya toprak düşebilir. Yoldaki parçalara da dikkat et.'),
  TrafficSign('T-11', 'Yaya geçidi uyarısı', SignGroup.tehlike,
      'İleride yaya geçidi var. Yavaşla; geçen veya geçmek üzere olan yayaya yol ver.'),
  TrafficSign('T-12', 'Okul geçidi uyarısı', SignGroup.tehlike,
      'Yakında okul geçidi var. Çocuklar aniden yola çıkabilir.'),
  TrafficSign('T-13', 'Bisiklet geçebilir', SignGroup.tehlike,
      'Yola bisikletliler çıkabilir. Yavaşla ve çevreyi gözle.'),
  TrafficSign('T-14a', 'Ehli hayvanlar geçebilir', SignGroup.tehlike,
      'Yola inek ve koyun gibi evcil hayvanlar çıkabilir.'),
  TrafficSign('T-14b', 'Vahşi hayvanlar geçebilir', SignGroup.tehlike,
      'Yola aniden yabani hayvan çıkabilir. Özellikle gece dikkatli ol.'),
  TrafficSign('T-15', 'Yolda çalışma', SignGroup.tehlike,
      'İleride yol çalışması var. Yavaşla, işaretçilere ve geçici levhalara uy.'),
  TrafficSign('T-16', 'Işıklı işaret cihazı', SignGroup.tehlike,
      'İleride trafik ışığı var. Durmaya hazır ol.'),
  TrafficSign('T-17', 'Havaalanı (alçak uçuş)', SignGroup.tehlike,
      'Alçaktan uçan uçakların ani gürültüsü dikkatini dağıtmasın.'),
  TrafficSign('T-18', 'Yandan rüzgâr', SignGroup.tehlike,
      'Direksiyonu sıkı tut, hızını azalt. Köprü ve tünel çıkışlarında dikkatli ol.'),
  TrafficSign('T-19', 'İki yönlü trafik', SignGroup.tehlike,
      'Tek yönlü yol bitiyor, karşıdan araç gelecek. Sağda kal.'),
  TrafficSign('T-20', 'Dikkat', SignGroup.tehlike,
      'Özel levhası olmayan bir tehlikeyi bildirir. Varsa altındaki ek levhayı oku.'),
  TrafficSign('T-21', 'Kontrolsüz kavşak', SignGroup.tehlike,
      'Kavşakta ışık, levha veya görevli yoktur. Yavaşla ve genel geçiş hakkı kurallarını uygula.'),
  TrafficSign('T-22a', 'Ana yol-tali yol kavşağı', SignGroup.tehlike,
      'Kalın çizgi senin yolundur ve ana yoldur. İki yandan tali yol bağlanır.'),
  TrafficSign('T-22b', 'Ana yol-tali yol kavşağı (sağdan)', SignGroup.tehlike,
      'Ana yoldasın, sağdan bir tali yol bağlanıyor.'),
  TrafficSign('T-22c', 'Ana yol-tali yol kavşağı (soldan)', SignGroup.tehlike,
      'Ana yoldasın, soldan bir tali yol bağlanıyor.'),
  TrafficSign('T-22d', 'Ana yolda önce sağdan, sonra soldan tali yol', SignGroup.tehlike,
      'Şekil aşağıdan yukarıya okunur: önce sağdaki, sonra soldaki yol gelir.'),
  TrafficSign('T-22e', 'Ana yolda önce soldan, sonra sağdan tali yol', SignGroup.tehlike,
      'Şekil aşağıdan yukarıya okunur: önce soldaki, sonra sağdaki yol gelir.'),
  TrafficSign('T-23a', 'Sağdan ana yola giriş', SignGroup.tehlike,
      'Sağdan katılan araçlar olabilir. Hızını ve şeridini buna göre ayarla.'),
  TrafficSign('T-23b', 'Soldan ana yola giriş', SignGroup.tehlike,
      'Soldan katılan araçlar olabilir. Hızını ve şeridini buna göre ayarla.'),
  TrafficSign('T-24', 'Dönel kavşak yaklaşımı', SignGroup.tehlike,
      'İleride dönel kavşak var. Yavaşla; kavşağın içindeki araçlara yol ver.'),
  TrafficSign('T-25', 'Kontrollü demir yolu geçidi', SignGroup.tehlike,
      'İleride bariyerli demir yolu geçidi var. Bariyer kapalıyken veya inerken geçilmez.'),
  TrafficSign('T-26', 'Kontrolsüz demir yolu geçidi', SignGroup.tehlike,
      'Geçitte bariyer yoktur. Dur, iki yönü kontrol et, tren gelmiyorsa geç.'),
  TrafficSign('T-27a', 'Kontrolsüz demir yolu geçidi (tek hat)', SignGroup.tehlike,
      'Geçidin hemen önündedir. Tek çarpı, tek ray hattı olduğunu gösterir.'),
  TrafficSign('T-27b', 'Kontrolsüz demir yolu geçidi (çok hat)', SignGroup.tehlike,
      'Geçidin hemen önündedir. Birden fazla hat vardır; bir tren geçince diğerini de kontrol et.'),
  TrafficSign('T-28a-b', 'Demir yolu geçidine 300 m', SignGroup.tehlike,
      'Üç çizgi, geçide yaklaşık 300 metre kaldığını gösterir.'),
  TrafficSign('T-29a-b', 'Demir yolu geçidine 200 m', SignGroup.tehlike,
      'İki çizgi, geçide yaklaşık 200 metre kaldığını gösterir.'),
  TrafficSign('T-30a-b', 'Demir yolu geçidine 100 m', SignGroup.tehlike,
      'Tek çizgi, geçide yaklaşık 100 metre kaldığını gösterir.'),
  TrafficSign('T-33a', 'Tehlikeli viraj yön levhası', SignGroup.tehlike,
      'Virajın yönünü gösterir. Okun gösterdiği tarafa dönecek şekilde yavaşla.'),
  TrafficSign('T-36', 'Düşük banket', SignGroup.tehlike,
      'Yolun kenarı asfalttan alçaktır. Tekerleğini bankete düşürme.'),
  TrafficSign('T-37', 'Gizli buzlanma', SignGroup.tehlike,
      'Yolda görünmeyen buz olabilir. Hızını azalt, takip mesafesini artır.'),
  TrafficSign('T-38', 'Trafik sıkışıklığı', SignGroup.tehlike,
      'İleride araç kuyruğu oluşabilir. Yavaşla, ani frene hazır ol.'),
  TrafficSign('T-39', 'Tramvay hattı ile oluşan kavşak', SignGroup.tehlike,
      'İleride tramvay yolu var. Raylı sistem araçlarına dikkat et.'),

  // Durma ve park
  TrafficSign('P-1', 'Park etmek yasaktır', SignGroup.tanzim,
      'Park edilmez ama duraklanabilir. Tek çizgi park yasağını, çarpı ise duraklama yasağını da anlatır.'),
  TrafficSign('P-2', 'Duraklamak ve park etmek yasaktır', SignGroup.tanzim,
      'Çarpı işareti hem duraklamanın hem park etmenin yasak olduğunu gösterir.'),
  TrafficSign('P-3a', 'Park yeri', SignGroup.bilgi,
      'Bu alanda park edilebilir. Varsa ek levhadaki sınırlamalara uyulur.'),
  TrafficSign('P-3b', 'Kaldırım üstüne park yeri', SignGroup.bilgi,
      'Araç, tamamı kaldırımda olacak şekilde park edilir.'),
  TrafficSign('P-3c', 'Yarısı kaldırımda park yeri', SignGroup.bilgi,
      'Aracın bir yanı kaldırımda, diğer yanı yolda kalacak şekilde park edilir.'),
  TrafficSign('P-3f', 'Kapalı park yeri', SignGroup.bilgi,
      'Üstü kapalı otoparkı gösterir.'),
  TrafficSign('P-3g', 'Park et, metroyla devam et', SignGroup.bilgi,
      'Aracını bırakıp metroya geçebileceğin park yerini gösterir.'),
  TrafficSign('P-3h', 'Park et, tramvayla devam et', SignGroup.bilgi,
      'Aracını bırakıp tramvaya geçebileceğin park yerini gösterir.'),

  // Bilgi
  TrafficSign('B-14a', 'Yaya geçidi', SignGroup.bilgi,
      'Geçidin bulunduğu yeri gösterir. Geçen veya geçmek üzere olan yayaya yol verilir.'),
  TrafficSign('B-14b', 'Okul geçidi', SignGroup.bilgi,
      'Okul geçidinin bulunduğu yeri gösterir. Öğrencilere yol verilir.'),
  TrafficSign('B-14c', 'Yaya bölgesi', SignGroup.bilgi,
      'Belirtilen saatlerde taşıtların giremeyeceği yaya bölgesini gösterir.'),
  TrafficSign('B-15', 'Hastane', SignGroup.bilgi,
      'Yakında hastane var. Gereksiz gürültü yapma, korna çalma.'),
  TrafficSign('B-16', 'Tek yönlü yol (okla gösterilen yönde)', SignGroup.bilgi,
      'Trafik yalnızca okun gösterdiği yönde akar.'),
  TrafficSign('B-16b', 'İleri tek yönlü yol', SignGroup.bilgi,
      'Girdiğin yol tek yönlüdür, karşıdan araç gelmez.'),
  TrafficSign('B-17', 'Çıkmaz yol', SignGroup.bilgi,
      'Yolun ilerisinde taşıtlar için çıkış yoktur.'),
  TrafficSign('B-18', 'Otoyol başlangıcı', SignGroup.bilgi,
      'Otoyol kuralları başlar. Yaya, bisiklet, at arabası ve traktör giremez.'),
  TrafficSign('B-19', 'Otoyol sonu', SignGroup.bilgi,
      'Otoyol ve otoyol kuralları sona ermiştir.'),
  TrafficSign('B-20', 'Motorlu taşıt yolu', SignGroup.bilgi,
      'Yalnızca motorlu taşıtların kullandığı yol başlar.'),
  TrafficSign('B-21', 'Motorlu taşıt yolu sonu', SignGroup.bilgi,
      'Motorlu taşıt yolu sona ermiştir.'),
  TrafficSign('B-22', 'Durak', SignGroup.bilgi,
      'Toplu taşıma araçlarının yolcu indirip bindirdiği yeri gösterir.'),
  TrafficSign('B-23', 'İlk yardım', SignGroup.bilgi,
      'İlk yardım alınabilecek yeri gösterir. Acil durumda 112 aranır.'),
  TrafficSign('B-24', 'Tamirhane', SignGroup.bilgi,
      'Araç onarımı yapılan yeri gösterir.'),
  TrafficSign('B-25', 'Telefon', SignGroup.bilgi,
      'Telefon bulunan yeri gösterir.'),
  TrafficSign('B-26', 'Akaryakıt istasyonu', SignGroup.bilgi,
      'Yakıt alınabilecek yeri gösterir.'),
  TrafficSign('B-27', 'Otel veya motel', SignGroup.bilgi,
      'Konaklama yerini gösterir.'),
  TrafficSign('B-28', 'Lokanta', SignGroup.bilgi,
      'Yemek yenebilecek yeri gösterir.'),
  TrafficSign('B-29', 'Çayhane veya kafeterya', SignGroup.bilgi,
      'Mola verip bir şeyler içebileceğin yeri gösterir.'),
  TrafficSign('B-30', 'Çeşme', SignGroup.bilgi,
      'Su alınabilecek yeri gösterir.'),
  TrafficSign('B-31', 'Piknik yeri', SignGroup.bilgi,
      'Piknik ve dinlenme alanını gösterir.'),
  TrafficSign('B-32', 'Yürüyüş yolu başlangıcı', SignGroup.bilgi,
      'Yürüyüşe çıkılabilecek yeri gösterir.'),
  TrafficSign('B-33', 'Kamp yeri', SignGroup.bilgi,
      'Çadır kurulabilecek alanı gösterir.'),
  TrafficSign('B-34', 'Karavanlı kamp yeri', SignGroup.bilgi,
      'Karavanla konaklanabilecek alanı gösterir.'),
  TrafficSign('B-35', 'Çadırlı ve karavanlı kamp yeri', SignGroup.bilgi,
      'Hem çadır hem karavanla konaklanabilecek alanı gösterir.'),
  TrafficSign('B-37', 'Karşıdan gelene göre öncelikli geçiş', SignGroup.oncelik,
      'Daralan yolda öncelik sendedir; karşıdan gelen bekler. Yine de yolun boş olduğundan emin ol.'),
  TrafficSign('B-38', 'Ana yol', SignGroup.oncelik,
      'Ana yoldasın. Kavşaklarda geçiş hakkı sendedir.'),
  TrafficSign('B-39', 'Ana yol bitimi', SignGroup.oncelik,
      'Ana yol önceliğin sona erdi. Sonraki kavşaklarda buna göre davran.'),
  TrafficSign('B-40', 'Jandarma', SignGroup.bilgi,
      "Jandarma karakolunu gösterir. Acil çağrı numarası 112'dir."),
  TrafficSign('B-41', 'Polis', SignGroup.bilgi,
      "Polis merkezini gösterir. Acil çağrı numarası 112'dir."),
  TrafficSign('B-42', 'Yangın tehlikesi', SignGroup.bilgi,
      "Orman yangını tehlikesi olan bölge. Ateş yakma, izmarit atma. Yangın görürsen 112'yi ara."),
  TrafficSign('B-43', 'Radyo frekansı', SignGroup.bilgi,
      'Yol bilgisi dinlenebilecek radyo yayınının frekansını gösterir.'),
  TrafficSign('B-44', 'Danışma', SignGroup.bilgi,
      'Bilgi alınabilecek yeri gösterir.'),
  TrafficSign('B-45a', 'Merdivenli yaya geçidi', SignGroup.bilgi,
      'Yayaların merdivenle kullandığı alt veya üst geçidi gösterir.'),
  TrafficSign('B-45c', 'Rampalı engelli geçidi', SignGroup.bilgi,
      'Tekerlekli sandalye için rampa bulunduğunu gösterir.'),
  TrafficSign('B-46', 'Yüzme yeri', SignGroup.bilgi,
      'Plaj veya yüzülebilecek yeri gösterir.'),
  TrafficSign('B-49', 'Tünel', SignGroup.bilgi,
      'Tünele giriliyor. Işıklarını yak; tünelde geri gitme, dönme, park etme.'),
  TrafficSign('B-49b', 'Su altı tüneli', SignGroup.bilgi,
      'Yol, suyun altından geçen bir tünelle devam eder.'),
  TrafficSign('B-53a', 'U dönüşü yeri', SignGroup.bilgi,
      'Geri dönüş yapılabilecek yeri gösterir.'),
  TrafficSign('B-55a', 'Kaçış rampası', SignGroup.bilgi,
      'Freni tutmayan araçların durabilmesi için yapılmış rampayı gösterir.'),
  TrafficSign('B-55c', 'Kaçış rampasına 500 m', SignGroup.bilgi,
      'İleride, freni boşalan araçların sığınabileceği bir rampa olduğunu bildirir.'),
  TrafficSign('B-56', 'Yaya öncelikli yol', SignGroup.bilgi,
      'Yayalar yolun tamamını kullanabilir. Çok yavaş ilerle ve yayaya öncelik ver.'),
  TrafficSign('B-57', 'Yaya öncelikli yol sonu', SignGroup.bilgi,
      'Yaya öncelikli bölge sona ermiştir.'),
  TrafficSign('B-58a', 'Tren istasyonu', SignGroup.bilgi,
      'Demir yolu istasyonunu gösterir.'),
  TrafficSign('B-58b', 'Otobüs terminali', SignGroup.bilgi,
      'Otobüs terminalini gösterir.'),
  TrafficSign('B-59', 'Tramvay istasyonu', SignGroup.bilgi,
      'Tramvaya binilebilecek yeri gösterir.'),
];

/// Levhanın adını ele vermeyen açıklamalar. Birden çok levhaya uyabilecek olanlar bilerek yoktur.
const _clues = <String, String>{
  'TT-1':
      'Kavşağa gelen sürücü yavaşlar, gerekirse durur ve geçiş hakkını öteki yoldaki araçlara bırakır.',
  'TT-2':
      'Yol boş görünse bile tekerlekler tam olarak hareketsiz kalmadan geçilmez.',
  'TT-3':
      'Yol daralmaktadır; bu levhayı gören sürücü, öteki yönden yaklaşan araçların geçmesini bekler.',
  'B-37':
      'Yol daralmaktadır; ilk geçme hakkı bu levhayı gören sürücünündür, öteki yönden yaklaşan bekler.',
  'B-38':
      'Sürücü, kavşaklarda geçiş hakkının kendisinde olduğu bir yoldadır.',
  'B-39':
      'Sürücünün kavşaklardaki geçiş önceliği bu noktadan sonra kalkar.',
  'TT-4':
      'Taşıtlar yola bu yönden giremez; öteki yönden trafik akabilir.',
  'TT-5':
      'Yol, iki yönden de bütün araçlara kapatılmıştır.',
  'TT-6':
      'Yola otomobil ve kamyon giremez, iki tekerlekli motorlu taşıtlar girebilir.',
  'TT-20':
      'Yükü dâhil eni 2,30 metreyi aşan araçlar yola alınmaz.',
  'TT-21':
      'Alçak köprü veya tünellerden önce görülür; yükü dâhil 3,50 metreyi aşan araçlar geçemez.',
  'TT-22':
      'Boyu 10 metreyi aşan araçlar yola alınmaz.',
  'TT-23':
      'Sınır aracın toplam ağırlığına değil, tek aksa binen yüke konmuştur.',
  'TT-24':
      'Yüküyle birlikte toplamı 7 tonu aşan araçlar yola alınmaz.',
  'TT-25':
      'Aynı yönde giden iki araç arasında en az 70 metre bırakılması zorunludur.',
  'TT-26c':
      'Sürücünün geldiği yöne geri dönmesi yasaktır.',
  'TT-27':
      'Bu yol kesiminde sürücülerin sollama yapması yasaktır.',
  'TT-28':
      'Sollama yasağı yalnızca yük taşıyan büyük araçların sürücülerini bağlar.',
  'TT-29-50':
      'Saatte 50 kilometrenin üzerine çıkmak yasaktır.',
  'TT-29b':
      'Belirli bir alandaki bütün yollarda saatte 30 kilometrenin üzerine çıkılamaz.',
  'TT-30':
      'Hastane çevresi gibi sessizlik gereken yerlerde korna çalınması yasaklanmıştır.',
  'TT-31':
      'Sınır kapısındaki denetim için her araç durmak zorundadır.',
  'TT-32':
      'Daha önce levhalarla konmuş hız ve geçme sınırlarının tamamı kalkmıştır.',
  'P-1':
      'Yolcu indirmek için kısa süre durulabilir, ancak araç uzun süre bırakılamaz.',
  'P-2':
      'Yolcu indirmek için bile kısa süreliğine durulamaz.',
  'TT-35c':
      'Hiçbir yöne dönülemez, yalnızca düz devam edilir.',
  'TT-35d':
      'Düz gitmek ve sağa dönmek serbesttir, sola dönülemez.',
  'TT-35e':
      'Düz gitmek ve sola dönmek serbesttir, sağa dönülemez.',
  'TT-35f':
      'Düz devam edilemez, iki yandan birine dönülür.',
  'TT-35g':
      'Sürücü, önündeki kavşakta sağa dönmek zorundadır.',
  'TT-35h':
      'Sürücü, önündeki kavşakta sola dönmek zorundadır.',
  'TT-36a':
      'Yoldaki ada veya engel, sürücünün solunda kalacak şekilde geçilir.',
  'TT-36b':
      'Yoldaki ada veya engel, sürücünün sağında kalacak şekilde geçilir.',
  'TT-36c':
      'Yoldaki engelin hem sağından hem solundan geçilebilir.',
  'TT-37':
      'Dönel kavşakta orta bölümün çevresi okların yönünde dolaşılır.',
  'TT-38a':
      'Pedallı taşıt kullananlar bu yoldan gitmek zorundadır; başka taşıtlar buraya giremez.',
  'TT-39a':
      'Yalnızca yürüyenlere ayrılmıştır, hiçbir taşıt kullanamaz.',
  'TT-41a-30':
      'Güvenlik gerektirmedikçe saatte 30 kilometrenin altına inilmez.',
  'TT-41b-30':
      'Saatte en az 30 kilometreyle gitme zorunluluğu kalkmıştır.',
  'TT-42a':
      'Karlı ve buzlu yolda tekerleklere ek donanım takılmadan ilerlenemez.',
  'TT-42b':
      'Kar için tekerleklere takılan ek donanım bu noktadan sonra çıkarılabilir.',
  'TT-43a':
      'Turuncu plaka taşıyan araçların hangi tarafa gideceğini gösterir.',
  'TT-44a':
      'Yürüyenler ve pedal çevirenler, arada çizgi olmayan aynı yolu paylaşır.',
  'TT-45a':
      'Yürüyenler ve pedal çevirenler, çizgiyle bölünmüş yolun kendilerine ait kısmını kullanır.',
  'T-1a':
      'Yol ileride tek bir kez sağa doğru keskin biçimde kıvrılır.',
  'T-1b':
      'Yol ileride tek bir kez sola doğru keskin biçimde kıvrılır.',
  'T-2a':
      'Art arda gelen keskin dönemeçlerin ilki sağadır.',
  'T-2b':
      'Art arda gelen keskin dönemeçlerin ilki soladır.',
  'T-3a':
      'Yol ileride dikleşerek alçalır; küçük vitese geçilir ve motor freninden yararlanılır.',
  'T-3b':
      'Yol ileride dikleşerek yükselir; uygun vitese zamanında geçilir.',
  'T-4a':
      'Yolun genişliği ileride iki kenardan birden azalır.',
  'T-4b':
      'Yolun genişliği ileride yalnızca sağ kenardan azalır.',
  'T-4c':
      'Yolun genişliği ileride yalnızca sol kenardan azalır.',
  'T-5':
      'Yol, deniz araçları geçerken kalkan bir yapının üzerinden devam eder.',
  'T-6':
      'Yol ileride suyun kenarında sona erer.',
  'T-7':
      'Yol yüzeyinde çukur veya tümsekler vardır.',
  'T-9':
      'Tekerleklerden çakıl veya taş sıçrayabilir; takip mesafesi artırılır.',
  'T-10':
      'Yamaçtan yola taş veya toprak düşebilir.',
  'T-12':
      'İleride öğrencilerin karşıya geçtiği bir yer vardır; yaklaşırken yavaşlanır.',
  'T-13':
      'Yola pedallı taşıt kullananlar çıkabilir.',
  'T-14a':
      'Yola inek ve koyun gibi sahipli hayvanlar çıkabilir.',
  'T-14b':
      'Yola geyik ve domuz gibi yabani hayvanlar çıkabilir.',
  'T-15':
      'Yol üzerinde onarım ekipleri ve iş makineleri bulunabilir.',
  'T-16':
      'İleride trafik, kırmızı, sarı ve yeşil lambalarla yönetilmektedir.',
  'T-17':
      'Üstten geçen uçakların ani gürültüsü sürücüyü şaşırtabilir.',
  'T-18':
      'Araç açık kesimlerde hava akımıyla sürüklenebilir; direksiyon sıkı tutulur.',
  'T-19':
      'Tek yönlü yol sona ermekte, karşıdan da araç gelmektedir.',
  'T-20':
      'Kendine özgü levhası olmayan bir tehlikeyi bildirir.',
  'T-21':
      'İleride ışık, levha veya görevli bulunmayan bir yol kesişimi vardır.',
  'T-24':
      'İleride, ortasındaki adanın çevresinde dolaşılan bir yol kesişimi vardır.',
  'T-25':
      'İleride bariyerle kapatılabilen bir tren yolu geçişi vardır.',
  'T-26':
      'İleride bariyeri bulunmayan bir tren yolu geçişi vardır.',
  'T-27a':
      'Geçidin hemen önünde bulunur; üzerinden geçilecek ray hattının bir tane olduğunu gösterir.',
  'T-27b':
      'Geçidin hemen önünde bulunur; üzerinden geçilecek birden çok ray hattı olduğunu gösterir.',
  'T-28a-b':
      'Üzerindeki üç eğik çizgi, tren yolu geçişine kalan uzaklığı bildirir.',
  'T-29a-b':
      'Üzerindeki iki eğik çizgi, tren yolu geçişine kalan uzaklığı bildirir.',
  'T-30a-b':
      'Üzerindeki tek eğik çizgi, tren yolu geçişine kalan uzaklığı bildirir.',
  'T-33a':
      'Dönemecin içinde bulunur ve dönülecek tarafı okla gösterir.',
  'T-36':
      'Yolun kenarı asfalt yüzeyinden alçakta kalır; tekerlek dışarı düşürülmemelidir.',
  'T-37':
      'Yolda gözle fark edilmeyen donmuş bölümler olabilir.',
  'T-38':
      'İleride araç kuyruğu oluşabilir, ani frene hazır olunur.',
  'T-39':
      'Yol ileride şehir içi raylı taşıma hattıyla kesişir.',
  'P-3b':
      'Araç, bütün tekerlekleri yaya kaldırımına gelecek şekilde bırakılır.',
  'P-3c':
      'Araç, bir yanı yaya kaldırımında, öteki yanı yolda kalacak şekilde bırakılır.',
  'P-3f':
      'Araç, üstü örtülü bir yerde bırakılabilir.',
  'P-3g':
      'Araç burada bırakılır, yolculuk yer altı treniyle sürdürülür.',
  'P-3h':
      'Araç burada bırakılır, yolculuk cadde üzerinde giden raylı araçla sürdürülür.',
  'B-15':
      'Yakında yatarak tedavi yapılan bir sağlık kuruluşu vardır; gürültü yapılmaz.',
  'B-16':
      'Trafik bu yolda yalnızca işaret edilen tarafa doğru akar.',
  'B-17':
      'Yol ileride kapanır; araçlar geldiği yerden geri dönmek zorunda kalır.',
  'B-24':
      'Arızalanan aracın onarılabileceği yeri gösterir.',
  'B-26':
      'Aracın deposunun doldurulabileceği yeri gösterir.',
  'B-27':
      'Geceyi geçirmek için oda tutulabilecek yeri gösterir.',
  'B-28':
      'Yolcuların oturup sıcak yemek yiyebileceği işletmeyi gösterir.',
  'B-29':
      'Kısa bir mola verip çay veya kahve içilebilecek yeri gösterir.',
  'B-33':
      'Çadır kurularak konaklanabilecek alanı gösterir.',
  'B-42':
      'Çevredeki ormanda ateş yakılmaması ve izmarit atılmaması gerektiğini bildirir.',
  'B-43':
      'Yol bilgisi yayınının hangi kanaldan dinlenebileceğini gösterir.',
  'B-44':
      'Yol, konaklama veya gezilecek yerler hakkında soru sorulabilecek yeri gösterir.',
  'B-45a':
      'Yayaların basamaklarla inip çıktığı alt veya üst geçidi gösterir.',
  'B-45c':
      'Tekerlekli sandalye kullananlar için eğimli geçiş bulunduğunu gösterir.',
  'B-46':
      'Plaj veya denize girilebilecek alanı gösterir.',
  'B-49':
      'İçinde geri gidilmeyen, dönülmeyen ve park edilmeyen kapalı yol bölümünün başladığını bildirir.',
  'B-49b':
      'Yol, denizin veya nehrin altından geçerek devam eder.',
  'B-53a':
      'Geldiği yöne geri gitmek isteyen sürücülerin kullanabileceği yeri gösterir.',
  'B-55a':
      'Freni tutmayan araçların sığınıp durabileceği yerin burada olduğunu gösterir.',
  'B-55c':
      'Freni tutmayan araçların sığınabileceği yere yarım kilometre kaldığını bildirir.',
  'B-56':
      'Yürüyenler yolun tamamını kullanabilir; taşıtlar çok yavaş ilerler.',
  'B-58a':
      'Raylı sistemle şehirler arası yolculuğa başlanabilecek yeri gösterir.',
};

/// Açıklamadan levhayı bulma soruları: görselsiz, şıkları levha adlarıdır.
List<Question> signMeaningQuestions() => [
      for (final s in trafficSigns)
        if (_clues[s.id] case final clue?)
          Question(
            id: 'la_${s.id}',
            topic: Topic.trafik,
            sub: 'levha',
            text: 'Aşağıdaki açıklama hangi trafik levhasına aittir?\n"$clue"',
            options: [s.name, ...signDistractors(s, 3)],
            explanation: '${s.name}: ${s.description}',
          ),
    ];

/// Birbirine benzeyen iki levha ve aralarındaki fark.
typedef SignPair = ({String a, String b, String text});

const confusedSigns = <SignPair>[
  (
    a: 'T-11',
    b: 'B-14a',
    text: 'Üçgen levha geçide yaklaştığını haber verir, yavaşlarsın. Dörtgen mavi levha geçidin tam yerini gösterir.',
  ),
  (
    a: 'T-12',
    b: 'B-14b',
    text: 'Üçgen olan ileride okul geçidi bulunduğunu söyler. Dörtgen mavi olan geçidin yanında durur.',
  ),
  (
    a: 'P-1',
    b: 'P-2',
    text: 'Tek çizgide yolcu indirmek için kısa süre durabilirsin. Çarpı varsa duraklamak da yasaktır.',
  ),
  (
    a: 'TT-1',
    b: 'TT-2',
    text: 'Yol ver levhasında yol uygunsa durmadan geçebilirsin. Dur levhasında yol boş olsa bile tam durursun.',
  ),
  (
    a: 'TT-3',
    b: 'B-37',
    text: 'Senin yönünü gösteren ok kırmızıysa beklersin. Mavi dörtgende senin okun beyazdır ve öncelik sendedir.',
  ),
  (
    a: 'TT-4',
    b: 'TT-5',
    text: 'Kırmızı zeminde beyaz çizgi yalnızca bu yönden girişi yasaklar. Kırmızı çerçeveli boş daire yolu iki yönden de taşıtlara kapatır.',
  ),
  (
    a: 'TT-6',
    b: 'TT-18',
    text: 'Yalnızca otomobil çizilmişse motosiklet girebilir. Otomobilin yanında motosiklet de varsa hiçbir motorlu taşıt giremez.',
  ),
  (
    a: 'TT-8',
    b: 'TT-38a',
    text: 'Kırmızı kenarlı olan bisikletin girmesini yasaklar. Mavi olan bisikletlilerin bu yolu kullanmasını zorunlu kılar.',
  ),
  (
    a: 'TT-12',
    b: 'TT-39a',
    text: 'Kırmızı kenarlı olan yayaya yolu kapatır. Mavi olan yolu yalnızca yayalara ayırır.',
  ),
  (
    a: 'TT-29-50',
    b: 'TT-41a-30',
    text: 'Kırmızı kenar en yüksek hızı, mavi zemin en düşük hızı bildirir.',
  ),
  (
    a: 'TT-29-50',
    b: 'TT-33-50',
    text: 'Kırmızı kenar sınırı başlatır. Kırmızısı olmayan, üstü çizgili levha aynı sınırı bitirir.',
  ),
  (
    a: 'TT-27',
    b: 'TT-28',
    text: 'Kırmızı çizilen taşıt otomobilse geçme yasağı bütün sürücüleri, kamyonsa yalnızca kamyonları bağlar.',
  ),
  (
    a: 'TT-20',
    b: 'TT-21',
    text: 'Siyah üçgenler yanlardaysa genişlik, üstte ve alttaysa yükseklik sınırlanmıştır.',
  ),
  (
    a: 'TT-23',
    b: 'TT-24',
    text: 'Aks simgesi varsa sınır tek dingile binen yüktür. Yalnızca ton yazıyorsa taşıtın yüklü ağırlığıdır.',
  ),
  (
    a: 'TT-35a',
    b: 'TT-35g',
    text: 'Düz ok, levhanın bulunduğu yerden sağa gideceğini söyler. Kıvrılan ok, sağa ilerideki kavşakta döneceğini söyler.',
  ),
  (
    a: 'TT-37',
    b: 'T-24',
    text: 'Mavi daire adanın çevresinde dönmeni zorunlu kılar. Üçgen, ileride dönel kavşak olduğu için seni uyarır.',
  ),
  (
    a: 'TT-44a',
    b: 'TT-45a',
    text: 'Arada çizgi yoksa yaya ve bisikletli yolu paylaşır. Çizgi varsa herkes kendi bölümünü kullanır.',
  ),
  (
    a: 'T-1a',
    b: 'T-2a',
    text: 'Tek kıvrımlı ok bir viraj olduğunu bildirir. Zikzak ok, ilki sağa olan art arda virajları bildirir.',
  ),
  (
    a: 'T-9',
    b: 'T-10',
    text: 'İlkinde tehlike yerdedir, tekerlekten taş sıçrar. İkincisinde tehlike yandadır, yamaçtan taş düşer.',
  ),
  (
    a: 'T-14a',
    b: 'T-14b',
    text: 'İnek evcil hayvanları, sıçrayan geyik yabani hayvanları bildirir.',
  ),
  (
    a: 'T-25',
    b: 'T-26',
    text: 'Çit simgesi geçidin bariyerli, tren simgesi bariyersiz olduğunu anlatır.',
  ),
  (
    a: 'T-19',
    b: 'B-16b',
    text: 'Üçgendeki iki ok karşıdan da araç geleceğini söyler. Mavi dörtgendeki tek ok yolun tek yönlü olduğunu gösterir.',
  ),
  (
    a: 'B-38',
    b: 'B-39',
    text: 'Sarı kare ana yolda olduğunu gösterir. Üstü çizgiliyse ana yol önceliğin bitmiştir.',
  ),
  (
    a: 'B-18',
    b: 'B-20',
    text: 'Yeşil zemin otoyolun, mavi zemin motorlu taşıt yolunun başladığını gösterir. İkisine de yaya ve bisiklet giremez.',
  ),
  (
    a: 'TT-26c',
    b: 'B-53a',
    text: 'Kırmızı kenarlı olan U dönüşünü yasaklar. Mavi olan geri dönebileceğin yeri gösterir.',
  ),
];

/// Günün levhası. Aynı gün herkeste aynıdır; bütün levhalar bitmeden tekrar etmez.
TrafficSign signOfDay(DateTime now) {
  final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2024)).inDays;
  final n = trafficSigns.length;
  // Art arda günlerde hep aynı gruptan levha gelmesin diye adım adım atlanır.
  var step = 47;
  while (step.gcd(n) != 1) {
    step++;
  }
  return trafficSigns[day * step % n];
}
