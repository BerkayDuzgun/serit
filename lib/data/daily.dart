/// Günün sınavının tarih hesapları. Sınav, takvim gününden türetilir; bu yüzden internet olmadan
/// bütün telefonlarda aynıdır. Soruları [QuestionBank.buildDailyExam] seçer.
library;

const trMonths = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// Bugünden geriye doğru kaç günün sınavı çözülebilir.
const dailyWindow = 30;

/// Sınav kaydında `no` alanına yazılan gün: 22 Aralık 2026 -> 20261222.
int dayCode(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

DateTime dayOfCode(int code) => DateTime(code ~/ 10000, code ~/ 100 % 100, code % 100);

/// Yaz saati ve saat diliminden etkilenmeyen gün sırası.
int dayIndex(DateTime d) => DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2026)).inDays;

/// "22 Aralık"
String dayName(DateTime d) => '${d.day} ${trMonths[d.month - 1]}';

/// [day] gününün sınavı [today] tarihinde çözülebilir mi?
bool dailyOpen(DateTime day, DateTime today) {
  final ago = dayIndex(today) - dayIndex(day);
  return ago >= 0 && ago <= dailyWindow;
}
