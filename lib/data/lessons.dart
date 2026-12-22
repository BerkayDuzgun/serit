import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

enum BlockType { heading, text, bullet, note }

class Lesson {
  Lesson(this.id, this.topic, this.minutes, this.title);
  final String id;
  final Topic topic;
  final int minutes;
  final String title;
  final List<(BlockType, String)> blocks = [];
}

List<Lesson> parseLessons(String src) {
  final out = <Lesson>[];
  for (final raw in src.split('\n')) {
    final l = raw.trim();
    if (l.isEmpty || (l.startsWith('#') && !l.startsWith('##'))) continue;
    if (l.startsWith('@')) {
      final p = l.substring(1).trim().split(' ');
      out.add(Lesson(p[0], Topic.values.byName(p[1]), int.parse(p[2]), p.skip(3).join(' ')));
    } else if (l.startsWith('##')) {
      out.last.blocks.add((BlockType.heading, l.substring(2).trim()));
    } else if (l.startsWith('- ')) {
      out.last.blocks.add((BlockType.bullet, l.substring(2)));
    } else if (l.startsWith('!')) {
      out.last.blocks.add((BlockType.note, l.substring(1).trim()));
    } else {
      out.last.blocks.add((BlockType.text, l));
    }
  }
  return out;
}

final Future<List<Lesson>> lessons =
    rootBundle.loadString('assets/dersler/dersler.txt').then(parseLessons);
