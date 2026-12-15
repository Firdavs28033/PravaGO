import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import 'presentation/dev_gallery_screen.dart';

/// Routes that exist only in the dev flavour.
final devRoutes = <RouteBase>[
  GoRoute(
    path: Routes.devGallery,
    builder: (context, state) => const DevGalleryScreen(),
  ),
];
