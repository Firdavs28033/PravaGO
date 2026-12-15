import 'app/config/app_config.dart';
import 'bootstrap.dart';
import 'features/dev_gallery/dev_routes.dart';

/// Dev flavour: local backend over HTTP, DEV banner, component gallery with
/// synthetic data. `flutter run --flavor dev -t lib/main_dev.dart`
Future<void> main() => bootstrap(AppConfig.dev(), extraRoutes: devRoutes);
