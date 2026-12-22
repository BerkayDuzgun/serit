import 'models.dart';

/// `assets/sorular/*.txt` dosyalarının biçimini okur. Biçim CONTRIBUTING.md içinde anlatılır.
List<Question> parseQuestions(String source, Topic topic) {
  final out = <Question>[];
  String? id, sub, text, explanation, scene, light, sign, correct;
  var wrong = <String>[];

  void flush(int line) {
    if (id == null) return;
    if (text == null || correct == null || wrong.length != 3 || explanation == null) {
      throw FormatException('$id eksik ya da hatalı (satır $line öncesi)');
    }
    out.add(Question(
      id: id!,
      topic: topic,
      sub: sub ?? '',
      text: text!,
      options: [correct!, ...wrong],
      explanation: explanation!,
      scene: scene,
      light: light,
      sign: sign,
    ));
    id = sub = text = explanation = scene = light = sign = correct = null;
    wrong = [];
  }

  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i].trim();
    if (l.isEmpty || l.startsWith('#')) continue;
    final body = l.substring(1).trim();
    if (l.startsWith('@')) {
      flush(i + 1);
      final p = body.split(RegExp(r'\s+'));
      id = p.first;
      sub = p.length > 1 ? p[1] : '';
    } else if (l.startsWith('?')) {
      text = body;
    } else if (l.startsWith('+')) {
      if (correct != null) throw FormatException('$id: birden çok doğru şık');
      correct = body;
    } else if (l.startsWith('- ')) {
      wrong.add(body);
    } else if (l.startsWith('!')) {
      explanation = body;
    } else if (l.startsWith('scene:')) {
      scene = l.substring(6).trim();
    } else if (l.startsWith('light:')) {
      light = l.substring(6).trim();
    } else if (l.startsWith('sign:')) {
      sign = l.substring(5).trim();
    } else {
      throw FormatException('Anlaşılmayan satır ${i + 1}: $l');
    }
  }
  flush(lines.length);
  return out;
}
