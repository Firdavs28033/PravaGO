abstract final class Routes {
  static const splash = '/';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const category = '/category';
  static const home = '/home';
  static const learn = '/learn';
  static const stats = '/stats';
  static const profile = '/profile';

  // Learn hub sub-pages (inside the tab shell).
  static const topics = '/learn/topics';
  static const tickets = '/learn/tickets';
  static const mistakes = '/learn/mistakes';
  static const signs = '/learn/signs';
  static String sign(String code) =>
      '/learn/signs/${Uri.encodeComponent(code)}';

  /// Full-screen practice run: `/practice/<topic|ticket|mistakes>/<id>`.
  static const practicePattern = '/practice/:mode/:id';
  static String practice(String mode, String id, {required String title}) =>
      Uri(
        path: '/practice/$mode/${Uri.encodeComponent(id)}',
        queryParameters: {'title': title},
      ).toString();

  /// Dev flavour only (see lib/main_dev.dart).
  static const devGallery = '/dev/gallery';
}
