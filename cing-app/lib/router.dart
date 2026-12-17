import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/add_booking.dart';
import 'screens/bookings.dart';
import 'screens/brief.dart';
import 'screens/chat.dart';
import 'screens/detail.dart';
import 'screens/device_log.dart';
import 'screens/inbox.dart';
import 'screens/login.dart';
import 'screens/pending.dart';
import 'screens/register.dart';
import 'screens/password.dart';
import 'screens/profile.dart';
import 'screens/properties.dart';
import 'screens/review.dart';
import 'screens/shell.dart';
import 'screens/checklist.dart';
import 'screens/cleaner_profile.dart';
import 'screens/cleaning.dart';
import 'screens/job_detail.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// 子頁轉場：新頁 opacity 0→1 + translateX(28→0)，約 .34s easeInOutCubic
CustomTransitionPage<void> _page(GoRouterState s, Widget child) => CustomTransitionPage<void>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, a, sa, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeInOutCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.07, 0), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', pageBuilder: (c, s) => _page(s, const LoginScreen())),
    GoRoute(path: '/register', pageBuilder: (c, s) => _page(s, const RegisterScreen())),
    GoRoute(path: '/pending', pageBuilder: (c, s) => _page(s, const PendingScreen())),
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => HostShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/properties', builder: (c, s) => const PropertiesScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/bookings', builder: (c, s) => const BookingsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/inbox', builder: (c, s) => const InboxScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
        ]),
      ],
    ),
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => CleanerShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/cleaning', builder: (c, s) => const CleaningScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/cleaner-chat', builder: (c, s) => const ChatScreen(cleaner: true)),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/cleaner-profile', builder: (c, s) => const CleanerProfileScreen()),
        ]),
      ],
    ),
    GoRoute(
      path: '/job/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, JobDetailScreen(id: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/checklist/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, ChecklistScreen(id: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/add-booking',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, const AddBookingScreen()),
    ),
    GoRoute(
      path: '/booking/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, DetailScreen(id: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/brief/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, BriefScreen(bookingId: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/review/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, ReviewScreen(id: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/chat/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, ChatScreen(threadId: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/password',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, const PasswordScreen()),
    ),
    GoRoute(
      path: '/devicelog',
      parentNavigatorKey: _rootKey,
      pageBuilder: (c, s) => _page(s, const DeviceLogScreen()),
    ),
  ],
);

/// 返回：有堆疊就 pop，否則回首頁
void goBack(BuildContext context, {String fallback = '/properties'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
