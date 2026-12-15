import 'app/config/app_config.dart';
import 'bootstrap.dart';

/// Staging flavour: HTTPS only, no dev gallery, no synthetic data.
Future<void> main() => bootstrap(AppConfig.staging());
