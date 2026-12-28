import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/domain/guest_access.dart';
import '../../features/account/presentation/guest_access_provider.dart';
import '../../features/account/presentation/locked_screen.dart';
import '../../features/account/presentation/sign_in_screen.dart';
import '../../features/arena/domain/bot_duel.dart';
import '../../features/arena/presentation/duel_lobby_screen.dart';
import '../../features/arena/presentation/duel_screen.dart';
import '../../features/arena/presentation/leaderboard_screen.dart';
import '../../features/exam/presentation/exam_intro_screen.dart';
import '../../features/exam/presentation/exam_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/keywords/presentation/keyword_drill_screen.dart';
import '../../features/keywords/presentation/keywords_screen.dart';
import '../../features/learn/presentation/learn_screen.dart';
import '../../features/learning/presentation/placement_intro_screen.dart';
import '../../features/learning/presentation/plan_screen.dart';
import '../../features/onboarding/presentation/category_screen.dart';
import '../../features/onboarding/presentation/language_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/practice/presentation/marathon_screen.dart';
import '../../features/practice/presentation/mistakes_screen.dart';
import '../../features/practice/presentation/quiz_screen.dart';
import '../../features/practice/presentation/saved_screen.dart';
import '../../features/practice/presentation/search_screen.dart';
import '../../features/practice/presentation/tickets_screen.dart';
import '../../features/practice/presentation/topics_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/signs/presentation/signs_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../providers.dart';
import 'routes.dart';

/// Extra top-level routes injected by an entrypoint. Only `main_dev.dart`
/// passes any (the component gallery), so dev-only code and synthetic data
/// are not reachable — and are tree-shaken — in staging and prod.
final extraRoutesProvider = Provider<List<RouteBase>>((ref) => const []);

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final location = state.uri.toString();
      return GuestAccess.isAlwaysOpen(location) ||
              !ref.read(appConfigProvider).limitsGuests
          ? null
          : guestRedirect(ref, location);
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.language,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.category,
        builder: (context, state) => const CategoryScreen(),
      ),
      GoRoute(
        path: Routes.practicePattern,
        redirect: (context, state) =>
            practiceModeFromPath(state.pathParameters['mode']) == null
            ? Routes.learn
            : null,
        builder: (context, state) => QuizScreen(
          mode: practiceModeFromPath(state.pathParameters['mode'])!,
          sourceId: state.pathParameters['id']!,
          title: state.uri.queryParameters['title'] ?? '',
          limit: int.tryParse(state.uri.queryParameters['n'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.keywordDrillPath,
        builder: (context, state) =>
            KeywordDrillScreen(group: state.uri.queryParameters['group']),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.placement,
        builder: (context, state) => const PlacementIntroScreen(),
      ),
      GoRoute(
        path: Routes.examRunPath,
        builder: (context, state) => ExamScreen(
          confirmAnswers: state.uri.queryParameters['confirm'] == '1',
        ),
      ),
      GoRoute(
        path: Routes.duelPath,
        builder: (context, state) => DuelScreen(
          duelId: state.uri.queryParameters['id'],
          bot: DuelBotLevel.parse(state.uri.queryParameters['bot']),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                builder: (context, state) => const LearnScreen(),
                routes: [
                  GoRoute(
                    path: 'topics',
                    builder: (context, state) => const TopicsScreen(),
                  ),
                  GoRoute(
                    path: 'tickets',
                    builder: (context, state) => const TicketsScreen(),
                  ),
                  GoRoute(
                    path: 'exam',
                    builder: (context, state) => const ExamIntroScreen(),
                  ),
                  GoRoute(
                    path: 'plan',
                    builder: (context, state) => const PlanScreen(),
                  ),
                  GoRoute(
                    path: 'mistakes',
                    builder: (context, state) => const MistakesScreen(),
                  ),
                  GoRoute(
                    path: 'marathon',
                    builder: (context, state) => const MarathonScreen(),
                  ),
                  GoRoute(
                    path: 'saved',
                    builder: (context, state) => const SavedScreen(),
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const SearchScreen(),
                  ),
                  GoRoute(
                    path: 'locked',
                    builder: (context, state) => const LockedScreen(),
                  ),
                  GoRoute(
                    path: 'keywords',
                    builder: (context, state) => const KeywordsScreen(),
                  ),
                  GoRoute(
                    path: 'signs',
                    builder: (context, state) => const SignsScreen(),
                    routes: [
                      GoRoute(
                        path: ':code',
                        builder: (context, state) => SignDetailScreen(
                          code: state.pathParameters['code']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.stats,
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'duels',
                    builder: (context, state) => const DuelLobbyScreen(),
                    routes: [
                      GoRoute(
                        path: 'leaderboard',
                        builder: (context, state) => const LeaderboardScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      ...ref.watch(extraRoutesProvider),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
