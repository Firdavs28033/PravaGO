import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/providers.dart';
import 'app/router/app_router.dart';
import 'core/db/app_database.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/presentation/settings_controller.dart';

/// Shared start-up for every flavour: open the local DB, load settings
/// before the first frame, then run the app.
Future<void> bootstrap(
  AppConfig config, {
  List<RouteBase> extraRoutes = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter'], ofl);
    final icons = await rootBundle.loadString(
      'assets/licences/material-design-icons.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Material Design Icons'], icons);
  });
  final db = AppDatabase();
  final settings = await SettingsRepository(db).load();
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        extraRoutesProvider.overrideWithValue(extraRoutes),
      ],
      child: const PravaGoApp(),
    ),
  );
}
