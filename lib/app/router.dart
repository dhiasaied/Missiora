import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/ms_icons.dart';
import '../features/auth/data/session_controller.dart';
import '../features/auth/domain/session.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/missions/presentation/issue_screen.dart';
import '../features/missions/presentation/mission_screen.dart';
import '../features/missions/presentation/missions_screen.dart';
import '../features/missions/presentation/role_board_screen.dart';
import '../features/proof/presentation/done_screen.dart';
import '../features/proof/presentation/proof_screen.dart';
import '../features/scan/presentation/scan_screen.dart';
import '../features/settings/presentation/appearance_screen.dart';
import '../features/settings/presentation/more_screen.dart';
import '../features/sync/presentation/conflict_screen.dart';
import '../features/sync/presentation/sync_screen.dart';
import 'shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/missions',
    refreshListenable: refresh,
    redirect: (context, state) {
      final at = state.matchedLocation;
      return switch (ref.read(sessionProvider)) {
        SessionRestoring() => at == '/opening' ? null : '/opening',
        SignedOut() => at == '/sign-in' ? null : '/sign-in',
        SignedIn() => at == '/sign-in' || at == '/opening' ? '/missions' : null,
      };
    },
    routes: [
      GoRoute(path: '/opening', builder: (_, __) => const OpeningScreen()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
              routes: [GoRoute(path: '/missions', builder: (_, __) => const MissionsScreen())]),
          StatefulShellBranch(
              routes: [GoRoute(path: '/board', builder: (_, __) => const RoleBoardScreen())]),
          StatefulShellBranch(
              routes: [GoRoute(path: '/scan', builder: (_, __) => const ScanScreen())]),
          StatefulShellBranch(
              routes: [GoRoute(path: '/more', builder: (_, __) => const MoreScreen())]),
        ],
      ),
      GoRoute(
        path: '/mission/:id',
        builder: (_, s) => MissionScreen(id: s.pathParameters['id']!),
        routes: [
          GoRoute(path: 'scan', builder: (_, s) => ScanScreen(missionId: s.pathParameters['id']!)),
          GoRoute(path: 'issue', builder: (_, s) => IssueScreen(id: s.pathParameters['id']!)),
          GoRoute(path: 'proof', builder: (_, s) => ProofScreen(id: s.pathParameters['id']!)),
          GoRoute(path: 'decide', builder: (_, s) => ConflictScreen(id: s.pathParameters['id']!)),
        ],
      ),
      GoRoute(path: '/done/:id', builder: (_, s) => DoneScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/sync', builder: (_, __) => const SyncScreen()),
      GoRoute(path: '/appearance', builder: (_, __) => const AppearanceScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class OpeningScreen extends StatelessWidget {
  const OpeningScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.ms.main,
        body: Center(child: Icon(MsIcons.mark, size: 112, color: context.ms.accent)),
      );
}
