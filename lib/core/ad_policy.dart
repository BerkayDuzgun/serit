/// Geçiş reklamının ne zaman gösterilebileceğine karar verir.
///
/// Söz: soru ekranında asla reklam yok. Geçiş reklamı yalnızca biten bir testin
/// sonuç ekranından çıkarken, aşağıdaki sınırların tamamı sağlanırsa gösterilir.
class AdPolicy {
  const AdPolicy._();

  static const freeSessions = 3;
  static const minGap = Duration(minutes: 12);
  static const maxPerDay = 4;
  static const minQuestions = 20;
  static const rewardAdFree = Duration(hours: 24);

  static bool canShowInterstitial({
    required DateTime now,
    required int finishedSessions,
    required int lastSessionQuestions,
    required int shownToday,
    DateTime? lastShown,
    DateTime? adFreeUntil,
  }) {
    if (adFreeUntil != null && now.isBefore(adFreeUntil)) return false;
    if (finishedSessions <= freeSessions) return false;
    if (lastSessionQuestions < minQuestions) return false;
    if (shownToday >= maxPerDay) return false;
    if (lastShown != null && now.difference(lastShown) < minGap) return false;
    return true;
  }
}
