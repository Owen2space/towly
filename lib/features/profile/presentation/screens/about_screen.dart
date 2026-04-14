import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// About Towly Screen
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const Text('About Towly',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                          fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // App Logo
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.neonBlue.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.neonBlue.withOpacity(0.4),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonBlue.withOpacity(0.3),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.local_shipping_rounded,
                          color: AppTheme.neonBlue, size: 48),
                    ).animate(delay: 100.ms).scale(curve: Curves.elasticOut),

                    const SizedBox(height: 20),

                    // App Name
                    const Text('TOWLY',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 32,
                            fontWeight: FontWeight.w700, color: AppTheme.textPrimary,
                            letterSpacing: 4))
                        .animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 8),

                    // Tagline
                    const Text(AppConstants.appTagline,
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                            color: AppTheme.textSecondary, letterSpacing: 1))
                        .animate(delay: 250.ms).fadeIn(),

                    const SizedBox(height: 6),

                    // Version
                    const Text('Version 1.0.0',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                            color: AppTheme.textMuted))
                        .animate(delay: 300.ms).fadeIn(),

                    const SizedBox(height: 32),

                    // Description
                    NeonGlassCard(
                      glowColor: AppTheme.neonBlue,
                      padding: const EdgeInsets.all(20),
                      child: const Text(
                        'Towly is Kenya\'s first on-demand tow truck service. '
                        'We connect drivers in need with professional tow truck operators, '
                        'making roadside assistance fast, reliable, and affordable.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                            color: AppTheme.textSecondary, height: 1.6),
                      ),
                    ).animate(delay: 350.ms).fadeIn().scale(begin: const Offset(0.95, 0.95)),

                    const SizedBox(height: 24),

                    // Features
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('What We Offer',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                                  fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          const SizedBox(height: 16),
                          _buildFeature(Icons.flash_on_rounded, '24/7 Availability',
                              'Round-the-clock service'),
                          const SizedBox(height: 12),
                          _buildFeature(Icons.verified_rounded, 'Verified Drivers',
                              'All drivers are licensed and vetted'),
                          const SizedBox(height: 12),
                          _buildFeature(Icons.payments_rounded, 'Flexible Payment',
                              'Cash or M-Pesa accepted'),
                          const SizedBox(height: 12),
                          _buildFeature(Icons.location_on_rounded, 'Real-time Tracking',
                              'Track your driver in real-time'),
                        ],
                      ),
                    ).animate(delay: 400.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Links
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildLink(Icons.article_rounded, 'Terms of Service', () {}),
                          _divider(),
                          _buildLink(Icons.privacy_tip_rounded, 'Privacy Policy', () {}),
                          _divider(),
                          _buildLink(Icons.gavel_rounded, 'Licenses', () {}),
                          _divider(),
                          _buildLink(Icons.code_rounded, 'Open Source', () {}),
                        ],
                      ),
                    ).animate(delay: 450.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Social Links
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _socialButton(Icons.language_rounded, () {}),
                        const SizedBox(width: 12),
                        _socialButton(Icons.facebook_rounded, () {}),
                        const SizedBox(width: 12),
                        _socialButton(Icons.alternate_email_rounded, () {}),
                      ],
                    ).animate(delay: 500.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Footer
                    const Text('Made with ❤️ for Kenya 🇰🇪',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                            color: AppTheme.textMuted))
                        .animate(delay: 550.ms).fadeIn(),

                    const SizedBox(height: 8),

                    const Text('© 2024 Towly. All rights reserved.',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                            color: AppTheme.textMuted))
                        .animate(delay: 600.ms).fadeIn(),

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

  Widget _buildFeature(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: AppTheme.neonBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.neonBlue, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                      fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
              Text(subtitle,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                      color: AppTheme.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLink(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.textSecondary, size: 20),
      title: Text(title,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
              color: AppTheme.textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          color: AppTheme.textMuted, size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }

  Widget _socialButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.darkBorder),
        ),
        child: Icon(icon, color: AppTheme.textSecondary, size: 20),
      ),
    );
  }

  Widget _divider() {
    return const Divider(color: AppTheme.darkBorder, height: 1, indent: 56, endIndent: 16);
  }
}
