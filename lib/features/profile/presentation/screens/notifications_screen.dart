import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Notifications Settings Screen
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _pushEnabled = true;
  bool _emailEnabled = false;
  bool _smsEnabled = true;
  bool _rideUpdates = true;
  bool _promotions = false;
  bool _driverMessages = true;
  bool _paymentAlerts = true;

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
                  const Text('Notifications',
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

                    // Notification Channels
                    const Text('Notification Channels',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 100.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildToggle(
                            icon: Icons.notifications_active_rounded,
                            title: 'Push Notifications',
                            subtitle: 'Receive notifications on this device',
                            value: _pushEnabled,
                            onChanged: (v) => setState(() => _pushEnabled = v),
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.email_rounded,
                            title: 'Email Notifications',
                            subtitle: 'Receive updates via email',
                            value: _emailEnabled,
                            onChanged: (v) => setState(() => _emailEnabled = v),
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.sms_rounded,
                            title: 'SMS Notifications',
                            subtitle: 'Receive SMS for important updates',
                            value: _smsEnabled,
                            onChanged: (v) => setState(() => _smsEnabled = v),
                          ),
                        ],
                      ),
                    ).animate(delay: 150.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Notification Types
                    const Text('Notification Types',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildToggle(
                            icon: Icons.local_shipping_rounded,
                            title: 'Ride Updates',
                            subtitle: 'Driver assigned, arrival, completion',
                            value: _rideUpdates,
                            onChanged: (v) => setState(() => _rideUpdates = v),
                            color: AppTheme.neonBlue,
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.chat_rounded,
                            title: 'Driver Messages',
                            subtitle: 'Messages from your driver',
                            value: _driverMessages,
                            onChanged: (v) => setState(() => _driverMessages = v),
                            color: AppTheme.neonPurple,
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.payment_rounded,
                            title: 'Payment Alerts',
                            subtitle: 'Payment confirmations and receipts',
                            value: _paymentAlerts,
                            onChanged: (v) => setState(() => _paymentAlerts = v),
                            color: AppTheme.neonGreen,
                          ),
                          _divider(),
                          _buildToggle(
                            icon: Icons.local_offer_rounded,
                            title: 'Promotions & Offers',
                            subtitle: 'Special deals and discounts',
                            value: _promotions,
                            onChanged: (v) => setState(() => _promotions = v),
                            color: AppTheme.warning,
                          ),
                        ],
                      ),
                    ).animate(delay: 250.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Info card
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline_rounded, color: AppTheme.neonBlue, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'You can manage notification permissions in your device settings.',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
                                  color: AppTheme.textSecondary, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 300.ms).fadeIn(),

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

  Widget _divider() {
    return const Divider(color: AppTheme.darkBorder, height: 1, indent: 70, endIndent: 16);
  }
}
