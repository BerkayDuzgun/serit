import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/bank.dart';
import '../data/models.dart';
import 'readiness.dart';

class QStat {
  QStat({this.seen = 0, this.correct = 0, this.last = false, this.box = -1, this.due = 0});
  int seen, correct;
  bool last;

  /// Tekrar kutusu: -1 listede değil, 0 yeni yanlış, 1 bir kez düzeltildi.
  int box;

  /// Tekrar zamanı (epoch ms).
  int due;

  List<dynamic> toJson() => [seen, correct, last ? 1 : 0, box, due];
  factory QStat.fromJson(List<dynamic> j) =>
      QStat(seen: j[0], correct: j[1], last: j[2] == 1, box: j[3], due: j[4]);
}

class ExamRecord {
  ExamRecord(this.time, this.correct, this.wrong, this.blank, this.seconds, this.byTopic,
      {this.kind = ExamKind.yeni,
      this.no,
      this.total = examQuestionCount,
      this.duration = examDuration});
  final DateTime time;
  final int correct, wrong, blank, seconds;
  final Map<Topic, int> byTopic;
  final ExamKind kind;

  /// Sabit denemede deneme numarası, günün sınavında gün kodu (20261222).
  final int? no;
  final int total;
  final Duration duration;

  int get score => total == 0 ? 0 : (correct * 100 / total).round();
  int get passCorrect => passCorrectFor(total);
  bool get passed => total > 0 && correct >= passCorrect;
  String get title => kind.label(no);

  Map<String, dynamic> toJson() => {
        't': time.millisecondsSinceEpoch,
        'c': correct,
        'w': wrong,
        'b': blank,
        's': seconds,
        'k': {for (final e in byTopic.entries) e.key.name: e.value},
        'kind': kind.name,
        if (no != null) 'no': no,
        'n': total,
        'd': duration.inSeconds,
      };

  /// Tür, soru sayısı ve süre alanları olmayan eski kayıtlar 50 soruluk deneme sayılır.
  factory ExamRecord.fromJson(Map<String, dynamic> j) => ExamRecord(
        DateTime.fromMillisecondsSinceEpoch(j['t']),
        j['c'],
        j['w'],
        j['b'],
        j['s'],
        {for (final t in Topic.values) t: (j['k'] as Map)[t.name] ?? 0},
        kind: ExamKind.parse(j['kind']),
        no: j['no'],
        total: j['n'] ?? examQuestionCount,
        duration: Duration(seconds: j['d'] ?? examDuration.inSeconds),
      );
}

/// Yarım kalan sınav; uygulama kapansa da kaldığı yerden sürer.
class ActiveExam {
  ActiveExam({
    required this.ids,
    required this.seed,
    required this.remaining,
    Map<String, int>? answers,
    Set<String>? marked,
    this.index = 0,
    this.kind = ExamKind.yeni,
    this.no,
    this.duration = examDuration,
  })  : answers = answers ?? {},
        marked = marked ?? {};
  final List<String> ids;
  final int seed;
  final ExamKind kind;

  /// Sabit denemede deneme numarası, günün sınavında gün kodu (20261222).
  final int? no;
  final Duration duration;

  /// Kalan süre (saniye).
  int remaining;
  int index;

  /// Soru kimliği -> seçilen şıkkın özgün sırası (0 doğru cevaptır).
  final Map<String, int> answers;
  final Set<String> marked;

  int get total => ids.length;
  String get title => kind.label(no);

  Map<String, dynamic> toJson() => {
        'ids': ids,
        'seed': seed,
        'rem': remaining,
        'i': index,
        'a': answers,
        'm': marked.toList(),
        'kind': kind.name,
        if (no != null) 'no': no,
        'd': duration.inSeconds,
      };
  factory ActiveExam.fromJson(Map<String, dynamic> j) => ActiveExam(
        ids: List<String>.from(j['ids']),
        seed: j['seed'],
        remaining: j['rem'],
        index: j['i'],
        answers: Map<String, int>.from(j['a']),
        marked: Set<String>.from(j['m']),
        kind: ExamKind.parse(j['kind']),
        no: j['no'],
        duration: Duration(seconds: j['d'] ?? examDuration.inSeconds),
      );
}

/// Sınav geri sayımı. Tik saymak yerine geçen süreyi ölçer, bu yüzden takılmalarda kaymaz.
/// Varsayılan ölçü [Stopwatch]'tır; cihaz saatinin değiştirilmesinden etkilenmez.
class ExamClock {
  ExamClock(int seconds, {Duration Function()? elapsed})
      : _left = Duration(seconds: seconds),
        _elapsed = elapsed ?? _stopwatch();

  static Duration Function() _stopwatch() {
    final w = Stopwatch()..start();
    return () => w.elapsed;
  }

  final Duration Function() _elapsed;
  Duration _left;
  Duration? _from;

  Duration get left {
    final f = _from;
    final l = f == null ? _left : _left - (_elapsed() - f);
    return l.isNegative ? Duration.zero : l;
  }

  /// Ekranda gösterilecek saniye; süre tam bitmeden 0 olmaz.
  int get seconds => (left.inMicroseconds / Duration.microsecondsPerSecond).ceil();

  /// Gösterilen saniyenin değişeceği ana kadar beklenecek süre.
  Duration get untilNextSecond => Duration(milliseconds: left.inMilliseconds % 1000 + 5);

  void start() => _from ??= _elapsed();

  void pause() {
    _left = left;
    _from = null;
  }
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Direksiyon sınavı kontrol listesinin kayıt anahtarı.
const drivingListKey = 'direksiyon_listesi';

class AppStore extends ChangeNotifier {
  AppStore(this._prefs, this.bank, {DateTime Function()? clock}) : now = clock ?? DateTime.now {
    _read();
  }

  static late AppStore I;

  final SharedPreferences _prefs;
  final QuestionBank bank;
  final DateTime Function() now;

  Map<String, QStat> stats = {};
  Set<String> favorites = {};
  Map<String, int> days = {};
  List<ExamRecord> exams = [];
  Set<String> readLessons = {};
  Set<String> knownSigns = {};

  /// Konu testi kimliği -> en iyi doğru sayısı (10 üzerinden).
  Map<String, int> testBest = {};

  /// Levha turunda bir dakikadaki en çok doğru.
  int rushBest = 0;

  /// Kazanılan rozetlerin adları.
  Set<String> badges = {};
  ActiveExam? activeExam;
  DateTime? examDate;
  int dailyGoal = 30;
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1;
  bool onboarded = false;

  int finishedSessions = 0;
  DateTime? lastInterstitial;
  int questionsSinceAd = 0;
  DateTime? adFreeUntil;
  Map<String, int> interstitialDays = {};

  void _read() {
    final raw = _prefs.getString('state');
    if (raw != null) {
      var broken = false;
      void read(void Function() f) {
        try {
          f();
        } catch (_) {
          broken = true;
        }
      }

      // Alanlar ayrı okunur: biri bozuksa ötekiler kaybolmaz.
      var j = const <String, dynamic>{};
      read(() => j = jsonDecode(raw) as Map<String, dynamic>);
      if (!broken) {
        DateTime? date(String k) => j[k] == null ? null : DateTime.fromMillisecondsSinceEpoch(j[k]);
        read(() => stats = {for (final e in (j['stats'] as Map).entries) e.key: QStat.fromJson(e.value)});
        read(() => favorites = Set<String>.from(j['fav']));
        read(() => days = Map<String, int>.from(j['days']));
        read(() => exams = [for (final e in j['exams']) ExamRecord.fromJson(e)]);
        read(() => readLessons = Set<String>.from(j['read']));
        read(() => knownSigns = Set<String>.from(j['known']));
        // Konu testlerinden önceki kayıtlarda bu alan yoktur.
        read(() => testBest = Map<String, int>.from(j['tests'] ?? const {}));
        read(() => rushBest = j['rush'] ?? 0);
        read(() => badges = Set<String>.from(j['badges'] ?? const []));
        read(() => examDate = date('examDate'));
        read(() => dailyGoal = j['goal']);
        read(() => themeMode = ThemeMode.values[j['theme']]);
        read(() => textScale = (j['scale'] as num).toDouble());
        read(() => onboarded = j['onb']);
        read(() => finishedSessions = j['fin']);
        read(() => lastInterstitial = date('lastAd'));
        read(() => adFreeUntil = date('adFree'));
        read(() => questionsSinceAd = j['adQ'] ?? 0);
        read(() => interstitialDays = Map<String, int>.from(j['adDays']));
      }
      // Bozuk kayıt uygulamayı açılamaz hâle getirmesin; kopyası saklanır.
      if (broken) _prefs.setString('state_bozuk', raw);
    }
    final ex = _prefs.getString('exam');
    if (ex != null) {
      try {
        final a = ActiveExam.fromJson(jsonDecode(ex));
        if (a.ids.isNotEmpty && a.ids.every(bank.byId.containsKey)) {
          a.index = a.index.clamp(0, a.ids.length - 1);
          activeExam = a;
        }
      } catch (_) {
        _prefs.remove('exam');
      }
    }
  }

  Timer? _debounce;

  void _changed() {
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), flush);
  }

  Future<void> flush() async {
    _debounce?.cancel();
    _debounce = null;
    await _prefs.setString(
        'state',
        jsonEncode({
          'stats': {for (final e in stats.entries) e.key: e.value.toJson()},
          'fav': favorites.toList(),
          'days': days,
          'exams': [for (final e in exams) e.toJson()],
          'read': readLessons.toList(),
          'known': knownSigns.toList(),
          'tests': testBest,
          'rush': rushBest,
          'badges': badges.toList(),
          'examDate': examDate?.millisecondsSinceEpoch,
          'goal': dailyGoal,
          'theme': themeMode.index,
          'scale': textScale,
          'onb': onboarded,
          'fin': finishedSessions,
          'lastAd': lastInterstitial?.millisecondsSinceEpoch,
          'adFree': adFreeUntil?.millisecondsSinceEpoch,
          'adDays': interstitialDays,
          'adQ': questionsSinceAd,
        }));
  }

  // --- Cevaplar ---

  void answer(String id, bool correct) {
    final s = stats.putIfAbsent(id, QStat.new);
    final t = now();
    s.seen++;
    if (correct) s.correct++;
    s.last = correct;
    if (!correct) {
      s.box = 0;
      s.due = t.millisecondsSinceEpoch;
    } else if (s.box >= 0 && s.due <= t.millisecondsSinceEpoch) {
      s.box++;
      s.due = t.add(const Duration(hours: 20)).millisecondsSinceEpoch;
      if (s.box >= 2) s.box = -1;
    }
    final k = dayKey(t);
    days[k] = (days[k] ?? 0) + 1;
    _changed();
  }

  bool isMistake(String id) => (stats[id]?.box ?? -1) >= 0;

  List<Question> get mistakes {
    final l = bank.all.where((q) => isMistake(q.id)).toList();
    l.sort((a, b) => stats[a.id]!.due.compareTo(stats[b.id]!.due));
    return l;
  }

  List<Question> get dueMistakes {
    final t = now().millisecondsSinceEpoch;
    return mistakes.where((q) => stats[q.id]!.due <= t).toList();
  }

  int seenCount(String id) => stats[id]?.seen ?? 0;

  void toggleFavorite(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    _changed();
  }

  void setSignKnown(String id, bool known) {
    known ? knownSigns.add(id) : knownSigns.remove(id);
    _changed();
  }

  void markLessonRead(String id) {
    if (readLessons.add(id)) _changed();
  }

  /// Biten konu testini kaydeder; yalnızca en iyi sonuç saklanır.
  void recordTest(String id, int correct, int total) {
    if (total <= 0) return;
    // Az sorulu test de 10 üzerinden saklanır; hepsi doğru değilse 10 olmaz.
    final score = (correct * 10 ~/ total).clamp(0, 10);
    if (score <= (testBest[id] ?? -1)) return;
    testBest[id] = score;
    _changed();
  }

  /// Levha turu sonucunu kaydeder; yeni rekorsa true döner.
  bool recordRush(int correct) {
    if (correct <= rushBest) return false;
    rushBest = correct;
    _changed();
    return true;
  }

  /// Karışık çalışma: en çok üçte biri tekrar zamanı gelen yanlışlar, beşte biri en zayıf ders,
  /// kalanı sınav dağılımına yakın az görülmüş sorulardır.
  List<Question> mixedPractice(int n, Random r) {
    final out = dueMistakes.take(n ~/ 3).toList();
    bool fresh(Question q) => !out.contains(q);
    final weak = weakestTopic;
    if (weak != null) {
      out.addAll(QuestionBank.pick(bank.of(weak).where(fresh), n ~/ 5, r, seenCount));
    }
    final rest = bank.buildExam(r, seenCount: seenCount)..shuffle(r);
    out.addAll(rest.where(fresh).take(n - out.length).toList());
    return out..shuffle(r);
  }

  // --- İlerleme ---

  String? _shownDay;

  /// Uygulama arka plandayken gün değiştiyse günlük bilgileri yeniler.
  void refreshDay() {
    final k = dayKey(now());
    final old = _shownDay;
    _shownDay = k;
    if (old != null && old != k) notifyListeners();
  }

  TopicProgress progress(Topic t) {
    var seen = 0, known = 0, total = 0;
    for (final q in bank.all) {
      if (q.topic != t) continue;
      total++;
      final s = stats[q.id];
      if (s != null && s.seen > 0) {
        seen++;
        if (s.last) known++;
      }
    }
    return TopicProgress(seen, known, total);
  }

  int get totalSeen => stats.values.where((s) => s.seen > 0).length;

  /// Yeterli veri yokken (30 sorudan az) tahmin gösterilmez.
  double? get passChance =>
      totalSeen < 30 ? null : passProbability({for (final t in Topic.values) t: progress(t)});

  Topic? get weakestTopic {
    final l = Topic.values.where((t) => progress(t).seen >= 5).toList();
    if (l.isEmpty) return null;
    l.sort((a, b) => progress(a).accuracy.compareTo(progress(b).accuracy));
    return progress(l.first).accuracy < 0.95 ? l.first : null;
  }

  int get solvedToday => days[dayKey(now())] ?? 0;

  /// Art arda çalışılan gün sayısı. Bugün henüz soru çözülmediyse seri bozulmuş sayılmaz.
  int get streak {
    final t = now();
    var d = DateTime(t.year, t.month, t.day);
    if ((days[dayKey(d)] ?? 0) == 0) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while ((days[dayKey(d)] ?? 0) > 0) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  int? get daysToExam {
    final e = examDate;
    if (e == null) return null;
    final t = now();
    return DateTime.utc(e.year, e.month, e.day).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
  }

  // --- Sınav ---

  Future<void> saveActiveExam(ActiveExam? e) async {
    activeExam = e;
    notifyListeners();
    if (e == null) {
      await _prefs.remove('exam');
    } else {
      await _prefs.setString('exam', jsonEncode(e.toJson()));
    }
  }

  ExamRecord finishExam(ActiveExam e) {
    var correct = 0, wrong = 0, blank = 0;
    final by = {for (final t in Topic.values) t: 0};
    for (final q in bank.resolve(e.ids)) {
      final a = e.answers[q.id];
      if (a == null) {
        blank++;
        continue;
      }
      answer(q.id, a == 0);
      if (a == 0) {
        correct++;
        by[q.topic] = by[q.topic]! + 1;
      } else {
        wrong++;
      }
    }
    final rec = ExamRecord(
        now(), correct, wrong, blank, max(0, e.duration.inSeconds - e.remaining), by,
        kind: e.kind, no: e.no, total: correct + wrong + blank, duration: e.duration);
    exams.add(rec);
    saveActiveExam(null);
    sessionFinished(rec.total);
    flush();
    return rec;
  }

  /// Numaralı denemelerin ya da günün sınavlarının en iyi sonuçları: numara veya gün kodu -> kayıt.
  Map<int, ExamRecord> bestByNo(ExamKind kind) {
    final out = <int, ExamRecord>{};
    for (final e in exams) {
      final no = e.no;
      if (e.kind != kind || no == null) continue;
      final old = out[no];
      if (old == null || e.score > old.score) out[no] = e;
    }
    return out;
  }

  /// Tamamlanan günün sınavı sayısı; aynı gün iki kez çözülürse bir sayılır.
  int get dailyDone => bestByNo(ExamKind.gunun).length;

  /// Sabit denemenin bütün çözümleri, eskiden yeniye.
  List<ExamRecord> fixedExamRecords(int no) =>
      exams.where((e) => e.kind == ExamKind.sabit && e.no == no).toList();

  /// [r] ile karşılaştırılacak önceki sınav: aynı numaralı deneme ya da gün varsa o, yoksa aynı
  /// uzunluktaki son sınav.
  ExamRecord? previousExam(ExamRecord r) {
    final i = exams.indexOf(r);
    final before = (i < 0 ? exams : exams.sublist(0, i)).reversed;
    if (r.no != null) {
      for (final e in before) {
        if (e.kind == r.kind && e.no == r.no) return e;
      }
    }
    for (final e in before) {
      if (e.total == r.total) return e;
    }
    return null;
  }

  void sessionFinished(int questions) {
    finishedSessions++;
    questionsSinceAd += questions;
    _changed();
  }

  // --- Reklam durumu ---

  bool get adFree => adFreeUntil != null && now().isBefore(adFreeUntil!);
  int get interstitialsToday => interstitialDays[dayKey(now())] ?? 0;

  void interstitialShown() {
    lastInterstitial = now();
    questionsSinceAd = 0;
    interstitialDays = {dayKey(now()): interstitialsToday + 1};
    _changed();
  }

  void grantAdFree(Duration d) {
    adFreeUntil = now().add(d);
    _changed();
  }

  // --- Ayarlar ---

  void update(VoidCallback f) {
    f();
    _changed();
  }

  /// Çalışma verilerini siler; görünüm ayarları ve reklamsız hak korunur.
  Future<void> resetProgress() async {
    stats = {};
    favorites = {};
    days = {};
    exams = [];
    readLessons = {};
    knownSigns = {};
    testBest = {};
    rushBest = 0;
    badges = {};
    await _prefs.remove(drivingListKey);
    await saveActiveExam(null);
    await _prefs.remove('state_bozuk');
    _changed();
    await flush();
  }
}
