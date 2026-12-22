import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

enum BlockType { heading, text, bullet, note }

typedef Block = (BlockType, String);

enum VisualType { sign, light, scene }

/// Ders içindeki görsel satırı: bir ya da birkaç levha, gösterge ışığı veya kavşak sahnesi.
class LessonVisual {
  const LessonVisual(this.type, this.ids);
  final VisualType type;
  final List<String> ids;

  static LessonVisual? parse(String l) {
    for (final t in VisualType.values) {
      final key = '${t.name}:';
      if (l.startsWith(key)) return LessonVisual(t, l.substring(key.length).trim().split(RegExp(r'\s+')));
    }
    return null;
  }
}

class Lesson {
  Lesson(this.id, this.topic, this.minutes, this.title);
  final String id;
  final Topic topic;
  final int minutes;
  final String title;

  /// Dersin kapsadığı alt konular ([Question.sub] ile aynı kodlar).
  List<String> subs = const [];
  final List<Block> blocks = [];

  /// Anahtar, görselin hangi sıradaki bloktan önce geleceğidir.
  final Map<int, LessonVisual> visuals = {};
}

Block parseBlock(String l) {
  if (l.startsWith('##')) return (BlockType.heading, l.substring(2).trim());
  if (l.startsWith('- ')) return (BlockType.bullet, l.substring(2).trim());
  if (l.startsWith('!')) return (BlockType.note, l.substring(1).trim());
  return (BlockType.text, l);
}

List<Lesson> parseLessons(String src) {
  final out = <Lesson>[];
  for (final raw in src.split('\n')) {
    final l = raw.trim();
    if (l.isEmpty || (l.startsWith('#') && !l.startsWith('##'))) continue;
    if (l.startsWith('@')) {
      final p = l.substring(1).trim().split(' ');
      out.add(Lesson(p[0], Topic.values.byName(p[1]), int.parse(p[2]), p.skip(3).join(' ')));
      continue;
    }
    final lesson = out.last;
    if (l.startsWith('subs:')) {
      lesson.subs = l.substring(5).trim().split(RegExp(r'\s+'));
      continue;
    }
    final v = LessonVisual.parse(l);
    if (v != null) {
      lesson.visuals[lesson.blocks.length] = v;
    } else {
      lesson.blocks.add(parseBlock(l));
    }
  }
  return out;
}

/// `loadString` 50 KB üstünde ayrı bir isolate açar; metin dosyaları için gerekmez.
Future<String> loadText(String asset) async {
  final d = await rootBundle.load(asset);
  return utf8.decode(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
}

final Future<List<Lesson>> lessons = loadText('assets/dersler/dersler.txt').then(parseLessons);
