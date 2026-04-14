import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/fare_calculator.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';
import '../../../../widgets/status_badge.dart';
import '../widgets/ride_request_card.dart';

/// Driver dashboard — online/offline toggle, incoming requests, stats
class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() =>
      _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends ConsumerState<DriverDashboardScreen> {
  bool _isOnline = false;
  bool _hasIncomingRequest = false;
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(auth),
                Expanded(
                  child: _selectedTab == 0
                      ? _buildHomeTab()
                      : _selectedTab == 1
                          ? _buildEarningsTab()
                          : _buildProfileTab(auth),
                ),
              ],
            ),
          ),

          // Incoming ride request overlay
          if (_hasIncomingRequest) _buildRideRequestOverlay(),

          // Bottom nav
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AuthState auth) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.neonGreen.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.neonGreen.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                auth.name?.substring(0, 1).toUpperCase() ?? 'D',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 18,
                  fontWeight: FontWeight.w700, color: AppTheme.neonGreen,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${auth.name?.split(' ').first ?? 'Driver'}',
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 16,
                    fontWeight: FontWeight.w600, color: AppTheme.textPrimary,
                  ),
                ),
                StatusBadge(status: _isOnline ? 'online' : 'offline'),
              ],
            ),
          ),
          // Online toggle
          GestureDetector(
            onTap: () {
              setState(() {
                _isOnline = !_isOnline;
                if (_isOnline) {
                  // Simulate incoming request after 3 seconds
                  Future.delayed(const Duration(seconds: 3), () {
                    if (mounted && _isOnline) {
                      setState(() => _hasIncomingRequest = true);
                    }
                  });
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 64,
              height: 34,
              decoration: BoxDecoration(
                color: _isOnline
                    ? AppTheme.neonGreen.withOpacity(0.2)
                    : AppTheme.darkCard,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: _isOnline ? AppTheme.neonGreen : AppTheme.darkBorder,
                  width: 1.5,
                ),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    left: _isOnline ? 32 : 2,
                    top: 2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _isOnline ? AppTheme.neonGreen : AppTheme.textMuted,
                        shape: BoxShape.circle,
                        boxShadow: _isOnline
                            ? [BoxShadow(color: AppTheme.neonGreen.withOpacity(0.4), blurRadius: 8)]
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 300.ms),
    );
  }

  Widget _buildHomeTab() {
    final todayEarnings = MockData.weeklyEarnings.last['amount'] as double;
    final todayTrips = MockData.weeklyEarnings.last['trips'] as int;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isOnline
                    ? [AppTheme.neonGreen.withOpacity(0.2), AppTheme.neonBlue.withOpacity(0.1)]
                    : [AppTheme.darkCard, AppTheme.darkSurface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isOnline ? AppTheme.neonGreen.withOpacity(0.4) : AppTheme.darkBorder,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  color: _isOnline ? AppTheme.neonGreen : AppTheme.textMuted,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isOnline ? 'You\'re Online' : 'You\'re Offline',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600,
                          color: _isOnline ? AppTheme.neonGreen : AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        _isOnline ? 'Waiting for ride requests...' : 'Toggle to start accepting rides',
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 20),

          // Today's stats
          const Text('Today\'s Summary',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
              .animate(delay: 150.ms).fadeIn(),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: NeonGlassCard(
                  glowColor: AppTheme.neonGreen,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.neonGreen, size: 24),
                      const SizedBox(height: 8),
                      Text(FareCalculator.format(todayEarnings),
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
                      const Text('Earnings Today', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NeonGlassCard(
                  glowColor: AppTheme.neonBlue,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.local_shipping_rounded, color: AppTheme.neonBlue, size: 24),
                      const SizedBox(height: 8),
                      Text('$todayTrips',
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 28, fontWeight: FontWeight.w700, color: AppTheme.neonBlue)),
                      const Text('Trips Today', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ),
            ],
          ).animate(delay: 200.ms).fadeIn(),

          const SizedBox(height: 20),

          // Quick actions
          const Text('Quick Actions',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
              .animate(delay: 250.ms).fadeIn(),

          const SizedBox(height: 12),

          Row(
            children: [
              _quickAction(Icons.history_rounded, 'Trip History', AppTheme.neonPurple,
                  () => context.push(AppRoutes.driverTripHistory)),
              const SizedBox(width: 12),
              _quickAction(Icons.bar_chart_rounded, 'Earnings', AppTheme.neonGreen,
                  () => context.push(AppRoutes.earnings)),
              const SizedBox(width: 12),
              _quickAction(Icons.person_rounded, 'Profile', AppTheme.neonBlue,
                  () => context.push(AppRoutes.profile)),
            ],
          ).animate(delay: 300.ms).fadeIn(),

          const SizedBox(height: 20),

          // Weekly earnings mini chart
          _buildWeeklyChart().animate(delay: 350.ms).fadeIn(),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: color, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final earnings = MockData.weeklyEarnings;
    final maxAmount = earnings.map((e) => e['amount'] as double).reduce((a, b) => a > b ? a : b);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('This Week\'s Earnings',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: earnings.map((day) {
                final amount = day['amount'] as double;
                final barHeight = (amount / maxAmount) * 80;
                final isToday = day['day'] == 'Sun';
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: isToday ? AppTheme.neonGreen : AppTheme.neonBlue.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isToday
                                ? [BoxShadow(color: AppTheme.neonGreen.withOpacity(0.3), blurRadius: 8)]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(day['day'] as String,
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                                color: isToday ? AppTheme.neonGreen : AppTheme.textMuted)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsTab() {
    return const Center(
      child: Text('Earnings Tab', style: TextStyle(color: AppTheme.textPrimary)),
    );
  }

  Widget _buildProfileTab(AuthState auth) {
    return const Center(
      child: Text('Profile Tab', style: TextStyle(color: AppTheme.textPrimary)),
    );
  }

  Widget _buildRideRequestOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: RideRequestCard(
            onAccept: () => setState(() => _hasIncomingRequest = false),
            onReject: () => setState(() => _hasIncomingRequest = false),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return GlassContainer(
      borderRadius: 0,
      blur: 20,
      backgroundColor: AppTheme.darkSurface.withOpacity(0.95),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _navItem(0, Icons.home_rounded, 'Home'),
          _navItem(1, Icons.bar_chart_rounded, 'Earnings'),
          _navItem(2, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.neonGreen.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? AppTheme.neonGreen : AppTheme.textMuted, size: 24),
            ),
            Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                color: isSelected ? AppTheme.neonGreen : AppTheme.textMuted,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
