import 'lessons.dart';

/// `assets/rehber` içindeki metinlerin ayrıştırıcıları.
(String, String, String) _header(String l) {
  final body = l.substring(1).trim();
  final space = body.indexOf(' ');
  final rest = body.substring(space + 1).split('|');
  return (body.substring(0, space), rest.first.trim(), rest.length > 1 ? rest[1].trim() : '');
}

Iterable<String> _lines(String src) =>
    src.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty && (!l.startsWith('#') || l.startsWith('##')));

class Tactic {
  const Tactic(this.title, this.body, {this.card = false});
  final String title;
  final String body;

  /// Ezber kartı: [body] dokununca görünür.
  final bool card;
}

class TacticGroup {
  TacticGroup(this.id, this.title, this.summary);
  final String id, title, summary;
  final List<Tactic> items = [];
}

List<TacticGroup> parseTactics(String src) {
  final out = <TacticGroup>[];
  String? title;
  for (final l in _lines(src)) {
    if (l.startsWith('@')) {
      final (id, name, summary) = _header(l);
      out.add(TacticGroup(id, name, summary));
    } else if (l.startsWith('+') || l.startsWith('?')) {
      title = l.substring(1).trim();
    } else {
      final card = l.startsWith('=');
      if (title == null) throw FormatException('Başlıksız taktik: $l');
      out.last.items.add(Tactic(title, card ? l.substring(1).trim() : l, card: card));
      title = null;
    }
  }
  return out;
}

class DrivingSection {
  DrivingSection(this.id, this.title, this.summary);
  final String id, title, summary;
  final List<Block> blocks = [];
  final Map<int, LessonVisual> visuals = {};

  /// Başlık, kimlik ve metin: işaretlenebilir liste maddeleri.
  final List<(String, String, String)> checks = [];
}

List<DrivingSection> parseDriving(String src) {
  final out = <DrivingSection>[];
  var heading = '';
  for (final l in _lines(src)) {
    if (l.startsWith('@')) {
      final (id, title, summary) = _header(l);
      out.add(DrivingSection(id, title, summary));
      heading = '';
      continue;
    }
    final s = out.last;
    if (l.startsWith('[]')) {
      final body = l.substring(2).trim();
      final space = body.indexOf(' ');
      // Liste başlığı, düz metin olarak değil maddelerin üstünde gösterilir.
      if (s.blocks.isNotEmpty && s.blocks.last.$1 == BlockType.heading) heading = s.blocks.removeLast().$2;
      s.checks.add((heading, body.substring(0, space), body.substring(space + 1).trim()));
      continue;
    }
    final v = LessonVisual.parse(l);
    if (v != null) {
      s.visuals[s.blocks.length] = v;
    } else {
      s.blocks.add(parseBlock(l));
    }
  }
  return out;
}

final Future<List<TacticGroup>> tactics = loadText('assets/rehber/taktikler.txt').then(parseTactics);
final Future<List<DrivingSection>> drivingGuide = loadText('assets/rehber/direksiyon.txt').then(parseDriving);
