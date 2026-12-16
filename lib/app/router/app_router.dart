import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/athlete_profile/presentation/profile_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/exercise_library/presentation/exercise_library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/training_programs/presentation/programs_screen.dart';
import '../../features/training_programs/presentation/session_plan_screen.dart';
import '../../features/training_programs/presentation/train_screen.dart';
import '../../features/workout_session/presentation/cardio_timer_screen.dart';
import '../../features/workout_session/presentation/live_session_screen.dart';
import '../../shared/widgets/section_card.dart';
import '../localization/l10n.dart';
import '../providers.dart';

/// Whether onboarding is done; `null` while the database is opening.
final _onboardedProvider = Provider<bool?>((ref) {
  final athlete = ref.watch(activeAthleteProvider);
  final seeded = ref.watch(librarySeedProvider);
  if (!athlete.hasValue || seeded.isLoading) return null;
  return athlete.value != null;
});

final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ValueNotifier<bool?>(null);
  ref.listen(_onboardedProvider, (_, next) => onboarded.value = next,
      fireImmediately: true);
  ref.onDispose(onboarded.dispose);

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: onboarded,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final done = onboarded.value;
      if (done == null) return loc == '/splash' ? null : '/splash';
      if (!done) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/onboarding' || loc == '/splash') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const DashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/train',
              builder: (_, _) => const TrainScreen(),
              routes: [
                GoRoute(
                  path: 'session/:id',
                  builder: (_, s) =>
                      SessionPlanScreen(scheduledId: s.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'cardio/:block',
                      builder: (_, s) => CardioTimerScreen(
                        scheduledId: s.pathParameters['id']!,
                        block: int.parse(s.pathParameters['block']!),
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'live/:sessionId',
                  builder: (_, s) => LiveSessionScreen(
                      sessionId: s.pathParameters['sessionId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/progress',
              builder: (context, _) => _Placeholder(
                icon: Icons.insights_outlined,
                title: context.l10n.navProgress,
                message: context.l10n.progressEmpty,
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/recovery',
              builder: (context, _) => _Placeholder(
                icon: Icons.bedtime_outlined,
                title: context.l10n.navRecovery,
                message: context.l10n.recoveryEmpty,
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, _) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'programs',
                  builder: (_, _) => const ProgramsScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (_, s) =>
                          ProgramDetailScreen(programId: s.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'library',
                  builder: (_, _) => const ExerciseLibraryScreen(),
                  routes: [
                    GoRoute(
                      path: 'exercise/:id',
                      builder: (_, s) =>
                          ExerciseDetailScreen(id: s.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'mobility/:id',
                      builder: (_, s) =>
                          MobilityDetailScreen(id: s.pathParameters['id']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.fitness_center_outlined),
            selectedIcon: const Icon(Icons.fitness_center),
            label: l10n.navTrain,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l10n.navProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bedtime_outlined),
            selectedIcon: const Icon(Icons.bedtime),
            label: l10n.navRecovery,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Honest empty state for sections whose data entry is not built yet.
class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(
        icon: icon,
        title: context.l10n.noDataYet,
        message: message,
      ),
    );
  }
}
