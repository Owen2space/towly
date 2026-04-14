import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';
import '../../../../widgets/status_badge.dart';

/// Profile screen — shared between customer and driver
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final isDriver = auth.role == UserRole.driver;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  NeonIconButton(
                    icon: Icons.arrow_back_ios_rounded,
                    onPressed: () => context.pop(),
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  const Text('Profile',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Profile card
                    NeonGlassCard(
                      glowColor: isDriver ? AppTheme.neonGreen : AppTheme.neonBlue,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Avatar
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: (isDriver ? AppTheme.neonGreen : AppTheme.neonBlue).withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: (isDriver ? AppTheme.neonGreen : AppTheme.neonBlue).withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                auth.name?.substring(0, 1).toUpperCase() ?? 'T',
                                style: TextStyle(
                                  fontFamily: 'Poppins', fontSize: 32, fontWeight: FontWeight.w700,
                                  color: isDriver ? AppTheme.neonGreen : AppTheme.neonBlue,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(auth.name ?? 'Towly User',
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                          const SizedBox(height: 4),
                          Text(auth.phone ?? '',
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppTheme.textSecondary)),
                          const SizedBox(height: 12),
                          StatusBadge(status: isDriver ? 'driver' : 'customer'),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.95, 0.95)),

                    const SizedBox(height: 20),

                    // Stats (driver only)
                    if (isDriver) ...[
                      Row(
                        children: [
                          Expanded(
                            child: GlassContainer(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: const [
                                  Text('4.8', style: TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.warning)),
                                  Text('Rating', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlassContainer(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: const [
                                  Text('234', style: TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.neonBlue)),
                                  Text('Trips', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlassContainer(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: const [
                                  Text('2yr', style: TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
                                  Text('Member', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ).animate(delay: 150.ms).fadeIn(),
                      const SizedBox(height: 20),
                    ],

                    // Menu items
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _menuItem(Icons.person_outline_rounded, 'Edit Profile',
                              () => context.push(AppRoutes.editProfile)),
                          _divider(),
                          _menuItem(Icons.notifications_outlined, 'Notifications',
                              () => context.push(AppRoutes.notifications)),
                          _divider(),
                          _menuItem(Icons.security_rounded, 'Privacy & Security',
                              () => context.push(AppRoutes.privacySecurity)),
                          _divider(),
                          _menuItem(Icons.help_outline_rounded, 'Help & Support',
                              () => context.push(AppRoutes.helpSupport)),
                          _divider(),
                          _menuItem(Icons.info_outline_rounded, 'About Towly',
                              () => context.push(AppRoutes.about)),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 20),

                    // Logout
                    NeonButton(
                      label: 'Sign Out',
                      onPressed: () {
                        ref.read(authStateProvider.notifier).logout();
                        context.go(AppRoutes.roleSelection);
                      },
                      color: AppTheme.error,
                      outlined: true,
                      icon: Icons.logout_rounded,
                    ).animate(delay: 250.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // App version
                    const Text('Towly v1.0.0 · Made for Kenya 🇰🇪',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textMuted))
                        .animate(delay: 300.ms).fadeIn(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.textSecondary, size: 22),
      title: Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppTheme.textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textMuted, size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }

  Widget _divider() {
    return const Divider(color: AppTheme.darkBorder, height: 1, indent: 56, endIndent: 16);
  }
}
