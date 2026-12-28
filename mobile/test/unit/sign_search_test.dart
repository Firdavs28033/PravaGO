import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/practice/domain/search.dart';

import '../helpers/signs.dart';

void main() {
  final signs = [
    testSign('2.5', 'Toʻxtamasdan harakatlanish taqiqlangan'),
    testSign('3.2', 'Harakatlanish taqiqlangan'),
    testSign('3.20', 'Quvib oʻtish taqiqlangan'),
    testSign('3.27', 'Тўхташ тақиқланган'),
  ];
  List<String> find(String query) => [
    for (final s in filterSigns(signs, query)) s.code,
  ];

  test('an empty query keeps every sign', () {
    expect(find(''), hasLength(4));
    expect(find('   '), hasLength(4));
  });

  test('a number finds the signs that start with it', () {
    expect(find('3.2'), ['3.2', '3.20', '3.27']);
    expect(find(' 3,20 '), ['3.20']);
    expect(find('9'), isEmpty);
  });

  test('every word must start a word of the name', () {
    expect(find('taqiq harakat'), ['2.5', '3.2']);
    expect(find('quvib'), ['3.20']);
    expect(find('ovib'), isEmpty);
  });

  test('apostrophes and script do not matter', () {
    expect(find("to'xta"), ['2.5', '3.27']);
    expect(find('қувиб'), ['3.20']);
  });
}
