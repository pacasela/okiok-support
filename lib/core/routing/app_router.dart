import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin_requests/presentation/admin_request_detail_page.dart';
import '../../features/admin_requests/presentation/admin_requests_page.dart';
import '../../features/admin_requests/presentation/create_admin_request_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/listings/presentation/listing_detail_page.dart';
import '../../features/listings/presentation/listings_page.dart';
import '../../features/moderation/presentation/moderation_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/payments/presentation/payment_detail_page.dart';
import '../../features/payments/presentation/payments_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/staff/presentation/audit_log_page.dart';
import '../../features/staff/presentation/staff_management_page.dart';
import '../../features/staff/presentation/staff_stats_page.dart';
import '../../features/tickets/presentation/create_ticket_page.dart';
import '../../features/tickets/presentation/ticket_detail_page.dart';
import '../../features/tickets/presentation/tickets_page.dart';
import '../../features/users/presentation/user_profile_page.dart';
import '../../features/users/presentation/users_page.dart';
import '../auth/auth_controller.dart';
import 'route_paths.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final onLogin = location == Routes.login;
      final onSplash = location == Routes.splash;

      if (auth.isLoading) {
        return (onLogin || onSplash) ? null : Routes.splash;
      }
      final staff = auth.value;
      if (staff == null) return onLogin ? null : Routes.login;
      if (onLogin || onSplash) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const DashboardPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tickets,
                builder: (_, _) => const TicketsPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, _) => const CreateTicketPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) =>
                        TicketDetailPage(ticketId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.users,
                builder: (_, _) => const UsersPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) =>
                        UserProfilePage(userId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.listings,
                builder: (_, _) => const ListingsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) =>
                        ListingDetailPage(listingId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.profile, builder: (_, _) => const ProfilePage()),
            ],
          ),
        ],
      ),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsPage()),
      GoRoute(path: Routes.moderation, builder: (_, _) => const ModerationPage()),
      GoRoute(
        path: Routes.payments,
        builder: (_, _) => const PaymentsPage(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => PaymentDetailPage(paymentId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.adminRequests,
        builder: (_, _) => const AdminRequestsPage(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const CreateAdminRequestPage()),
          GoRoute(
            path: ':id',
            builder: (_, state) =>
                AdminRequestDetailPage(requestId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: Routes.staff, builder: (_, _) => const StaffManagementPage()),
      GoRoute(path: Routes.audit, builder: (_, _) => const AuditLogPage()),
      GoRoute(path: Routes.staffStats, builder: (_, _) => const StaffStatsPage()),
    ],
  );
});
