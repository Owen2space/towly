import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/customer/presentation/screens/customer_home_screen.dart';
import '../../features/customer/presentation/screens/booking_screen.dart';
import '../../features/customer/presentation/screens/trip_tracking_screen.dart';
import '../../features/customer/presentation/screens/trip_history_screen.dart';
import '../../features/driver/presentation/screens/driver_dashboard_screen.dart';
import '../../features/driver/presentation/screens/driver_registration_screen.dart';
import '../../features/driver/presentation/screens/driver_trip_history_screen.dart';
import '../../features/driver/presentation/screens/earnings_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/privacy_security_screen.dart';
import '../../features/profile/presentation/screens/help_support_screen.dart';
import '../../features/profile/presentation/screens/about_screen.dart';
import '../providers/auth_provider.dart';

/// Route name constants
class AppRoutes {
  static const splash = '/';
  static const roleSelection = '/role-selection';
  static const login = '/login';
  static const otp = '/otp';
  static const customerHome = '/customer/home';
  static const booking = '/customer/booking';
  static const tripTracking = '/customer/tracking';
  static const tripHistory = '/customer/history';
  static const driverDashboard = '/driver/dashboard';
  static const driverRegistration = '/driver/registration';
  static const driverTripHistory = '/driver/history';
  static const earnings = '/driver/earnings';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const notifications = '/profile/notifications';
  static const privacySecurity = '/profile/privacy-security';
  static const helpSupport = '/profile/help-support';
  static const about = '/profile/about';
}

/// A [ChangeNotifier] that listens to auth state and notifies GoRouter
/// to re-run its redirect — without recreating the router itself.
class _RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  late AuthState _authState;

  _RouterNotifier(this._ref) {
    // Listen to auth changes and notify GoRouter to re-evaluate redirect
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      _authState = next;
      notifyListeners();
    });
    _authState = _ref.read(authStateProvider);
  }

  AuthState get authState => _authState;
}

final _routerNotifierProvider = Provider<_RouterNotifier>((ref) {
  return _RouterNotifier(ref);
});

/// The router is created ONCE and never recreated.
/// Auth changes only trigger a redirect re-evaluation via [refreshListenable].
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    // Tells GoRouter to re-run redirect when auth changes
    refreshListenable: notifier,
    redirect: (context, state) {
      final isLoggedIn = notifier.authState.isLoggedIn;
      final loc = state.matchedLocation;

      final isAuthRoute = loc == AppRoutes.splash ||
          loc == AppRoutes.roleSelection ||
          loc == AppRoutes.login ||
          loc == AppRoutes.otp;

      // Not logged in and trying to access a protected route → back to splash
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.splash;
      }

      // Already logged in but still on an auth screen → send to correct home
      // (only redirect from splash/role-selection, not from login/otp
      //  since the OTP screen itself calls context.go() after login)
      if (isLoggedIn && (loc == AppRoutes.splash || loc == AppRoutes.roleSelection)) {
        final role = notifier.authState.role;
        if (role == UserRole.driver) {
          return notifier.authState.isDriverRegistered
              ? AppRoutes.driverDashboard
              : AppRoutes.driverRegistration;
        }
        return AppRoutes.customerHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _buildPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        pageBuilder: (context, state) => _buildPage(state, const RoleSelectionScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) {
          final role = state.extra as String? ?? 'customer';
          return _buildPage(state, LoginScreen(role: role));
        },
      ),
      GoRoute(
        path: AppRoutes.otp,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _buildPage(
            state,
            OtpScreen(
              phone: extra['phone'] ?? '',
              role: extra['role'] ?? 'customer',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.customerHome,
        pageBuilder: (context, state) => _buildPage(state, const CustomerHomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.booking,
        pageBuilder: (context, state) => _buildPage(state, const BookingScreen()),
      ),
      GoRoute(
        path: AppRoutes.tripTracking,
        pageBuilder: (context, state) => _buildPage(state, const TripTrackingScreen()),
      ),
      GoRoute(
        path: AppRoutes.tripHistory,
        pageBuilder: (context, state) => _buildPage(state, const TripHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.driverDashboard,
        pageBuilder: (context, state) => _buildPage(state, const DriverDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.driverRegistration,
        pageBuilder: (context, state) => _buildPage(state, const DriverRegistrationScreen()),
      ),
      GoRoute(
        path: AppRoutes.driverTripHistory,
        pageBuilder: (context, state) => _buildPage(state, const DriverTripHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.earnings,
        pageBuilder: (context, state) => _buildPage(state, const EarningsScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) => _buildPage(state, const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        pageBuilder: (context, state) => _buildPage(state, const EditProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => _buildPage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.privacySecurity,
        pageBuilder: (context, state) => _buildPage(state, const PrivacySecurityScreen()),
      ),
      GoRoute(
        path: AppRoutes.helpSupport,
        pageBuilder: (context, state) => _buildPage(state, const HelpSupportScreen()),
      ),
      GoRoute(
        path: AppRoutes.about,
        pageBuilder: (context, state) => _buildPage(state, const AboutScreen()),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.error}')),
    ),
  );
});

/// Slide transition for all pages
CustomTransitionPage _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeInOutCubic));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}
