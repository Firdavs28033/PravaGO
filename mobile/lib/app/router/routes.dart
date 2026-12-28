abstract final class Routes {
  static const splash = '/';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const category = '/category';
  static const home = '/home';
  static const learn = '/learn';
  static const stats = '/stats';
  static const profile = '/profile';

  /// Full-screen Telegram sign-in.
  static const signIn = '/sign-in';

  // Learn hub sub-pages (inside the tab shell).
  static const topics = '/learn/topics';
  static const tickets = '/learn/tickets';
  static const mistakes = '/learn/mistakes';
  static const signs = '/learn/signs';
  static const exam = '/learn/exam';
  static const plan = '/learn/plan';
  static const marathon = '/learn/marathon';
  static const saved = '/learn/saved';
  static const search = '/learn/search';
  static const keywords = '/learn/keywords';

  /// Full-screen keyword memorising run; `group` limits it to one topic.
  static const keywordDrillPath = '/keywords/drill';
  static String keywordDrill(String? group) => group == null
      ? keywordDrillPath
      : '$keywordDrillPath?group=${Uri.encodeQueryComponent(group)}';

  /// Shown to a guest instead of a section that needs an account.
  static const locked = '/learn/locked';

  /// Duel lobby and rating table (inside the Profil tab).
  static const duels = '/profile/duels';
  static const duelLeaderboard = '/profile/duels/leaderboard';

  /// Full-screen duel: a new one, or `/duel?id=…` to continue or look at one.
  static const duelPath = '/duel';
  static String duel([String? id]) => id == null
      ? duelPath
      : Uri(path: duelPath, queryParameters: {'id': id}).toString();

  /// A duel against a computer opponent of the given level.
  static String botDuel(String level) =>
      Uri(path: duelPath, queryParameters: {'bot': level}).toString();

  /// Full-screen starting test intro (after onboarding, or from the hub).
  static const placement = '/placement';

  /// Full-screen exam run; `confirm=1` turns on answer confirmation.
  static const examRunPath = '/exam';
  static String examRun({required bool confirm}) =>
      confirm ? '$examRunPath?confirm=1' : examRunPath;
  static String sign(String code) =>
      '/learn/signs/${Uri.encodeComponent(code)}';

  /// Full-screen practice run: `/practice/<mode>/<id>`; `n` shortens a
  /// topic test.
  static const practicePattern = '/practice/:mode/:id';
  static String practice(
    String mode,
    String id, {
    required String title,
    int? limit,
  }) => Uri(
    path: '/practice/$mode/${Uri.encodeComponent(id)}',
    queryParameters: {'title': title, if (limit != null) 'n': '$limit'},
  ).toString();

  /// Dev flavour only (see lib/main_dev.dart).
  static const devGallery = '/dev/gallery';
}
