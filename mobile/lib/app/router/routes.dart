abstract final class Routes {
  static const splash = '/';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const category = '/category';
  static const home = '/home';
  static const learn = '/learn';
  static const stats = '/stats';
  static const profile = '/profile';

  /// Full-screen phone + SMS code sign-in.
  static const signIn = '/sign-in';

  // Learn hub sub-pages (inside the tab shell).
  static const topics = '/learn/topics';
  static const tickets = '/learn/tickets';
  static const mistakes = '/learn/mistakes';
  static const signs = '/learn/signs';
  static const exam = '/learn/exam';
  static const plan = '/learn/plan';

  /// Full-screen starting test intro (after onboarding, or from the hub).
  static const placement = '/placement';

  /// Full-screen AI instructor chat. Pass an `AiQuestionContext` as `extra`
  /// to open it about one question.
  static const aiTutor = '/ai';

  /// Full-screen exam run; `confirm=1` turns on answer confirmation.
  static const examRunPath = '/exam';
  static String examRun({required bool confirm}) =>
      confirm ? '$examRunPath?confirm=1' : examRunPath;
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
