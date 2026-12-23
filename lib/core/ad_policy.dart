/// Geçiş reklamının ne zaman gösterilebileceğine karar verir.
///
/// Söz: soru ekranında asla reklam yok. Geçiş reklamı yalnızca biten bir testin
/// sonuç ekranından çıkarken, aşağıdaki sınırların tamamı sağlanırsa gösterilir.
class AdPolicy {
  const AdPolicy._();

  static const freeSessions = 3;
  static const minGap = Duration(minutes: 8);
  static const maxPerDay = 6;

  /// Son geçiş reklamından beri çözülmesi gereken soru. Kısa testler toplanır.
  static const minQuestions = 20;

  static const rewardAdFree = Duration(hours: 24);

  static bool canShowInterstitial({
    required DateTime now,
    required int finishedSessions,
    required int questionsSinceAd,
    required int shownToday,
    DateTime? lastShown,
    DateTime? adFreeUntil,
  }) {
    if (adFreeUntil != null && now.isBefore(adFreeUntil)) return false;
    if (finishedSessions <= freeSessions) return false;
    if (questionsSinceAd < minQuestions) return false;
    if (shownToday >= maxPerDay) return false;
    if (lastShown != null && now.difference(lastShown) < minGap) return false;
    return true;
  }
}
