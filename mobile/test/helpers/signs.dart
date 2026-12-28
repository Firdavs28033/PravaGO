import 'dart:convert';
import 'dart:io';

import 'package:pravago/features/practice/domain/content.dart';

const _svg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
    '<circle cx="5" cy="5" r="4"/></svg>';

SignEntry testSign(
  String code,
  String name, {
  String group = 'prohibitory',
  String description = '',
  String svg = _svg,
}) => SignEntry(
  code: code,
  group: group,
  name: name,
  description: description,
  media: MediaItem(id: code, bytes: utf8.encode(svg), alt: name),
  synthetic: false,
);

/// The project's own road signs (`content/signs/`, see docs/ROAD_SIGNS.md).
List<SignEntry> committedSigns({String locale = 'uz_latn'}) {
  final file = File('../content/signs/signs.json').readAsStringSync();
  final data = jsonDecode(file) as Map<String, dynamic>;
  return [
    for (final s in (data['signs'] as List).cast<Map<String, dynamic>>())
      testSign(
        s['code'] as String,
        (s['name'] as Map<String, dynamic>)[locale] as String,
        group: s['group'] as String,
        description:
            (s['description'] as Map<String, dynamic>)[locale] as String,
        svg: File('../content/signs/assets/${s['code']}.svg')
            .readAsStringSync(),
      ),
  ];
}
