const _tr = {
  'İ': 'i', 'I': 'i', 'ı': 'i', 'î': 'i', 'Î': 'i', //
  'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g', 'Ç': 'c', 'ç': 'c',
  'Ü': 'u', 'ü': 'u', 'Û': 'u', 'û': 'u', 'Ö': 'o', 'ö': 'o', 'Â': 'a', 'â': 'a',
};
final _units = {for (final e in _tr.entries) e.key.codeUnitAt(0): e.value.codeUnitAt(0)};

/// Arama için sadeleştirir: büyük/küçük harf, Türkçe harf ve şapka farkı kalkar.
/// Uzunluk değişmez; sonuçtaki konumlar özgün metinde de geçerlidir.
String foldTr(String s) => String.fromCharCodes([
      for (final c in s.codeUnits) _units[c] ?? (c >= 0x41 && c <= 0x5A ? c + 0x20 : c),
    ]);

/// Arama kutusundaki metnin sadeleştirilmiş kelimeleri.
List<String> searchWords(String query) =>
    foldTr(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet().toList();

/// [folded] içinde kelimelerin tümü geçiyor mu?
bool matchesAll(String folded, List<String> words) => words.every(folded.contains);

/// Kelimelerin [text] içindeki yerleri; sıralı ve üst üste binenler birleşik.
List<(int, int)> matchRanges(String text, List<String> words) {
  final f = foldTr(text);
  final all = <(int, int)>[
    for (final w in words)
      if (w.isNotEmpty)
        for (var i = f.indexOf(w); i >= 0; i = f.indexOf(w, i + w.length)) (i, i + w.length),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final out = <(int, int)>[];
  for (final r in all) {
    if (out.isNotEmpty && r.$1 <= out.last.$2) {
      if (r.$2 > out.last.$2) out.last = (out.last.$1, r.$2);
    } else {
      out.add(r);
    }
  }
  return out;
}

/// Uzun metnin ilk eşleşme çevresindeki bölümü.
String excerpt(String text, List<String> words, {int before = 50}) {
  final r = matchRanges(text, words);
  if (r.isEmpty || r.first.$1 <= before) return text;
  final cut = text.indexOf(' ', r.first.$1 - before);
  return cut < 0 || cut >= r.first.$1 ? text : '… ${text.substring(cut + 1)}';
}
