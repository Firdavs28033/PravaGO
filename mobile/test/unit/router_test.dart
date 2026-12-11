import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/dev_gallery/dev_routes.dart';

List<String> _paths(List<RouteBase> routes) => [
  for (final r in routes) ...[if (r is GoRoute) r.path, ..._paths(r.routes)],
];

void main() {
  test('default router (staging/prod) has no dev gallery route', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final paths = _paths(c.read(routerProvider).configuration.routes);
    expect(
      paths,
      containsAll([Routes.home, Routes.learn, Routes.stats, Routes.profile]),
    );
    expect(paths, isNot(contains(Routes.devGallery)));
  });

  test('dev router includes the dev gallery', () {
    final c = ProviderContainer(
      overrides: [extraRoutesProvider.overrideWithValue(devRoutes)],
    );
    addTearDown(c.dispose);
    expect(
      _paths(c.read(routerProvider).configuration.routes),
      contains(Routes.devGallery),
    );
  });

  test('staging and prod entrypoints never import dev or synthetic code', () {
    for (final f in [
      'lib/main_staging.dart',
      'lib/main_prod.dart',
      'lib/bootstrap.dart',
      'lib/app/app.dart',
      'lib/app/router/app_router.dart',
    ]) {
      final imports = File(f)
          .readAsLinesSync()
          .where((l) => l.startsWith('import ') || l.startsWith('export '));
      for (final line in imports) {
        expect(line, isNot(contains('dev_gallery')), reason: f);
        expect(line, isNot(contains('synthetic')), reason: f);
      }
    }
  });

  test('synthetic fixtures are only imported by the dev gallery', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) => f.path.endsWith('.dart') && !f.path.contains('dev_gallery'),
        )
        .where((f) => f.readAsStringSync().contains('synthetic_samples.dart'))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty);
  });
}
