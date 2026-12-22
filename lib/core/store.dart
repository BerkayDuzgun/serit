import 'dart:async';
import 'dart:convert';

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
  ExamRecord(this.time, this.correct, this.wrong, this.blank, this.seconds, this.byTopic);
  final DateTime time;
  final int correct, wrong, blank, seconds;
  final Map<Topic, int> byTopic;
  int get score => correct * 2;
  bool get passed => correct >= examPassCorrect;

  Map<String, dynamic> toJson() => {
        't': time.millisecondsSinceEpoch,
        'c': correct,
        'w': wrong,
        'b': blank,
        's': seconds,
        'k': {for (final e in byTopic.entries) e.key.name: e.value},
      };
  factory ExamRecord.fromJson(Map<String, dynamic> j) => ExamRecord(
        DateTime.fromMillisecondsSinceEpoch(j['t']),
        j['c'],
        j['w'],
        j['b'],
        j['s'],
        {for (final t in Topic.values) t: (j['k'] as Map)[t.name] ?? 0},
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
  })  : answers = answers ?? {},
        marked = marked ?? {};
  final List<String> ids;
  final int seed;
  int remaining;
  int index;

  /// Soru kimliği -> seçilen şıkkın özgün sırası (0 doğru cevaptır).
  final Map<String, int> answers;
  final Set<String> marked;

  Map<String, dynamic> toJson() => {
        'ids': ids,
        'seed': seed,
        'rem': remaining,
        'i': index,
        'a': answers,
        'm': marked.toList(),
      };
  factory ActiveExam.fromJson(Map<String, dynamic> j) => ActiveExam(
        ids: List<String>.from(j['ids']),
        seed: j['seed'],
        remaining: j['rem'],
        index: j['i'],
        answers: Map<String, int>.from(j['a']),
        marked: Set<String>.from(j['m']),
      );
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
  ActiveExam? activeExam;
  DateTime? examDate;
  int dailyGoal = 30;
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1;
  bool onboarded = false;

  int finishedSessions = 0;
  DateTime? lastInterstitial;
  DateTime? adFreeUntil;
  Map<String, int> interstitialDays = {};

  void _read() {
    final raw = _prefs.getString('state');
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        DateTime? date(String k) => j[k] == null ? null : DateTime.fromMillisecondsSinceEpoch(j[k]);
        stats = {for (final e in (j['stats'] as Map).entries) e.key: QStat.fromJson(e.value)};
        favorites = Set<String>.from(j['fav']);
        days = Map<String, int>.from(j['days']);
        exams = [for (final e in j['exams']) ExamRecord.fromJson(e)];
        readLessons = Set<String>.from(j['read']);
        knownSigns = Set<String>.from(j['known']);
        examDate = date('examDate');
        dailyGoal = j['goal'];
        themeMode = ThemeMode.values[j['theme']];
        textScale = (j['scale'] as num).toDouble();
        onboarded = j['onb'];
        finishedSessions = j['fin'];
        lastInterstitial = date('lastAd');
        adFreeUntil = date('adFree');
        interstitialDays = Map<String, int>.from(j['adDays']);
      } catch (e) {
        // Bozuk kayıt uygulamayı açılamaz hâle getirmesin; kopyası saklanır.
        _prefs.setString('state_bozuk', raw);
      }
    }
    final ex = _prefs.getString('exam');
    if (ex != null) {
      try {
        final a = ActiveExam.fromJson(jsonDecode(ex));
        if (a.ids.every(bank.byId.containsKey)) activeExam = a;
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
          'examDate': examDate?.millisecondsSinceEpoch,
          'goal': dailyGoal,
          'theme': themeMode.index,
          'scale': textScale,
          'onb': onboarded,
          'fin': finishedSessions,
          'lastAd': lastInterstitial?.millisecondsSinceEpoch,
          'adFree': adFreeUntil?.millisecondsSinceEpoch,
          'adDays': interstitialDays,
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

  // --- İlerleme ---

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
        now(), correct, wrong, blank, examDuration.inSeconds - e.remaining, by);
    exams.add(rec);
    saveActiveExam(null);
    sessionFinished();
    flush();
    return rec;
  }

  void sessionFinished() {
    finishedSessions++;
    _changed();
  }

  // --- Reklam durumu ---

  bool get adFree => adFreeUntil != null && now().isBefore(adFreeUntil!);
  int get interstitialsToday => interstitialDays[dayKey(now())] ?? 0;

  void interstitialShown() {
    lastInterstitial = now();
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
    await saveActiveExam(null);
    _changed();
    await flush();
  }
}
