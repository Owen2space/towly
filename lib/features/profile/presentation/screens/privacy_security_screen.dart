import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Privacy & Security Settings Screen
class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _shareLocation = true;
  bool _shareRideHistory = false;
  bool _twoFactorAuth = false;
  bool _biometricLogin = false;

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
                  const Text('Privacy & Security',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                          fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Privacy Settings
                    const Text('Privacy',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 100.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildToggle(
                            icon: Icons.location_on_rounded,
                            title: 'Share Location',
                            subtitle: 'Allow drivers to see your location',
                            value: _shareLocation,
                            onChanged: (v) => setState(() => _shareLocation = v),
                            color: AppTheme.neonBlue,
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.history_rounded,
                            title: 'Share Ride History',
                            subtitle: 'Share trip data for better service',
                            value: _shareRideHistory,
                            onChanged: (v) => setState(() => _shareRideHistory = v),
                            color: AppTheme.neonPurple,
                          ),
                        ],
                      ),
                    ).animate(delay: 150.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Security Settings
                    const Text('Security',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildToggle(
                            icon: Icons.security_rounded,
                            title: 'Two-Factor Authentication',
                            subtitle: 'Add extra security to your account',
                            value: _twoFactorAuth,
                            onChanged: (v) => setState(() => _twoFactorAuth = v),
                            color: AppTheme.neonGreen,
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.fingerprint_rounded,
                            title: 'Biometric Login',
                            subtitle: 'Use fingerprint or face ID',
                            value: _biometricLogin,
                            onChanged: (v) => setState(() => _biometricLogin = v),
                            color: AppTheme.neonBlue,
                          ),
                        ],
                      ),
                    ).animate(delay: 250.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Action Items
                    const Text('Account Actions',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 300.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildActionItem(
                            icon: Icons.lock_reset_rounded,
                            title: 'Change Password',
                            subtitle: 'Update your account password',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Password change coming soon')),
                              );
                            },
                          ),
                          _divider(),
                          _buildActionItem(
                            icon: Icons.download_rounded,
                            title: 'Download My Data',
                            subtitle: 'Get a copy of your account data',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Data export initiated')),
                              );
                            },
                          ),
                          _divider(),
                          _buildActionItem(
                            icon: Icons.delete_forever_rounded,
                            title: 'Delete Account',
                            subtitle: 'Permanently delete your account',
                            onTap: () => _showDeleteDialog(),
                            color: AppTheme.error,
                          ),
                        ],
                      ),
                    ).animate(delay: 350.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Info card
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: const [
                          Icon(Icons.shield_rounded, color: AppTheme.neonGreen, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your data is encrypted and stored securely. We never share your personal information without your consent.',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                                  color: AppTheme.textSecondary, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 400.ms).fadeIn(),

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

  Widget _buildToggle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: (color ?? AppTheme.neonBlue).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color ?? AppTheme.neonBlue, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                        fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                Text(subtitle,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                        color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color ?? AppTheme.neonBlue,
            activeTrackColor: (color ?? AppTheme.neonBlue).withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: (color ?? AppTheme.neonBlue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? AppTheme.neonBlue, size: 20),
      ),
      title: Text(title,
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
              fontWeight: FontWeight.w500, color: color ?? AppTheme.textPrimary)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          color: AppTheme.textMuted, size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _divider() {
    return const Divider(color: AppTheme.darkBorder, height: 1, indent: 70, endIndent: 16);
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account?',
            style: TextStyle(fontFamily: 'Poppins', color: AppTheme.textPrimary)),
        content: const Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(fontFamily: 'Poppins', color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion cancelled'),
                  backgroundColor: AppTheme.error,
                ),
              );
            },
            child: const Text('Delete',
                style: TextStyle(fontFamily: 'Poppins', color: AppTheme.error,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
