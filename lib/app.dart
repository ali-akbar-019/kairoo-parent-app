import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/app_shell.dart';
import 'features/onboarding/onboarding.dart';
import 'features/sections.dart';
import 'core/widgets/parent_gate_guard.dart';
import 'features/demo/demo_screens.dart';

final _router = GoRouter(
  initialLocation: '/welcome',
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page unavailable')),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.error_outline, size: 42, color: Colors.grey),
      const SizedBox(height: 12),
      const Text('This page could not be opened.'),
      const SizedBox(height: 12),
      FilledButton(onPressed: () => context.go('/home'), child: const Text('Return home')),
    ]))),
  ),
  routes: [
    GoRoute(path: '/welcome', builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/playroom', builder: (c, s) => const ParentGateGuard(child: PlayroomScreen())),
    GoRoute(path: '/demo-lab', builder: (c, s) => const ParentGateGuard(child: DemoLabScreen())),
    GoRoute(path: '/signin', builder: (c, s) => const SignInScreen()),
    GoRoute(path: '/parent-profile', builder: (c, s) => const ParentProfileSetupScreen()),
    GoRoute(path: '/forgot-password', builder: (c, s) => const ForgotPasswordScreen()),
    GoRoute(path: '/parent-gate', builder: (c, s) => const ParentGateSetupScreen()),
    GoRoute(path: '/change-parent-pin', builder: (c, s) => const ParentGateGuard(child: ChangeParentPinScreen())),
    GoRoute(path: '/consent', builder: (c, s) => const ConsentSetupScreen()),
    GoRoute(path: '/child-setup', builder: (c, s) => const ChildSetupScreen()),
    GoRoute(path: '/child-edit', builder: (c, s) => const ParentGateGuard(child: ChildSetupScreen(isEditing: true))),
    ShellRoute(builder: (context, state, child) => AppShell(location: state.uri.path, child: child), routes: [
      GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
      GoRoute(path: '/learn', builder: (c, s) => const LearnScreen()),
      GoRoute(path: '/progress', builder: (c, s) => const ProgressScreen()),
      GoRoute(path: '/device', builder: (c, s) => const DeviceScreen()),
    ]),
    GoRoute(path: '/device-diagnostics', builder: (c, s) => const ParentGateGuard(child: DeviceDiagnosticsScreen())),
    GoRoute(path: '/pairing', builder: (c, s) => const ParentGateGuard(child: PairingScreen())),
    GoRoute(path: '/expressions', builder: (c, s) => const ParentGateGuard(child: ExpressionsScreen())),
    GoRoute(path: '/activity/:title', builder: (c, s) => ActivityDetailScreen(title: s.pathParameters['title'] ?? 'Activity')),
    GoRoute(path: '/controls', builder: (c, s) => const ParentGateGuard(child: ControlsScreen())),
    GoRoute(path: '/privacy', builder: (c, s) => const ParentGateGuard(child: PrivacyScreen())),
    GoRoute(path: '/notifications', builder: (c, s) => const ParentGateGuard(child: NotificationsScreen())),
    GoRoute(path: '/notification-settings', builder: (c, s) => const ParentGateGuard(child: NotificationSettingsScreen())),
    GoRoute(path: '/profile', builder: (c, s) => const ParentGateGuard(child: ProfileScreen())),
    GoRoute(path: '/settings', builder: (c, s) => const ParentGateGuard(child: SettingsScreen())),
    GoRoute(path: '/history', builder: (c, s) => const HistoryScreen()),
    GoRoute(path: '/achievements', builder: (c, s) => const AchievementsScreen()),
    GoRoute(path: '/session/:index', builder: (c, s) => SessionDetailScreen(index: int.tryParse(s.pathParameters['index'] ?? '') ?? 0)),
    GoRoute(path: '/learning-plan', builder: (c, s) => const ParentGateGuard(child: LearningPlanScreen())),
    GoRoute(path: '/personas', builder: (c, s) => const ParentGateGuard(child: PersonasScreen())),
    GoRoute(path: '/safety-report', builder: (c, s) => const ParentGateGuard(child: SafetyReportScreen())),
    GoRoute(path: '/account-settings', builder: (c, s) => const ParentGateGuard(child: AccountSettingsScreen())),
    GoRoute(path: '/help-support', builder: (c, s) => const HelpSupportScreen()),
    GoRoute(path: '/about', builder: (c, s) => const AboutKairooScreen()),
  ],
);

class KairooApp extends StatelessWidget {
  const KairooApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'KAIROO Parent', debugShowCheckedModeBanner: false,
    theme: buildKairooTheme(), routerConfig: _router,
  );
}
