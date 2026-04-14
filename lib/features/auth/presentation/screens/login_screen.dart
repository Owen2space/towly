import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Phone number login screen
class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  bool get _isDriver => widget.role == 'driver';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate OTP send delay
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => _isLoading = false);
      context.push(
        AppRoutes.otp,
        extra: {
          'phone': _phoneController.text.trim(),
          'role': widget.role,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Back button
                    NeonIconButton(
                      icon: Icons.arrow_back_ios_rounded,
                      onPressed: () => context.pop(),
                      color: AppTheme.textSecondary,
                    ).animate().fadeIn(duration: 300.ms),

                    const SizedBox(height: 40),

                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (_isDriver ? AppTheme.neonGreen : AppTheme.neonBlue)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (_isDriver
                                  ? AppTheme.neonGreen
                                  : AppTheme.neonBlue)
                              .withOpacity(0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isDriver
                                ? Icons.local_shipping_rounded
                                : Icons.directions_car_rounded,
                            color: _isDriver
                                ? AppTheme.neonGreen
                                : AppTheme.neonBlue,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isDriver ? 'Driver' : 'Customer',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isDriver
                                  ? AppTheme.neonGreen
                                  : AppTheme.neonBlue,
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn(),

                    const SizedBox(height: 20),

                    const Text(
                      'Enter your\nphone number',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        height: 1.2,
                      ),
                    ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),

                    const SizedBox(height: 8),

                    const Text(
                      'We\'ll send you a verification code',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ).animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 40),

                    // Phone input card
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Phone Number',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                              letterSpacing: 2,
                            ),
                            decoration: InputDecoration(
                              prefixText: '+254 ',
                              prefixStyle: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.neonBlue,
                              ),
                              hintText: '7XX XXX XXX',
                              hintStyle: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 20,
                                color: AppTheme.textMuted,
                                letterSpacing: 2,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your phone number';
                              }
                              if (value.length < 9) {
                                return 'Enter a valid Kenyan phone number';
                              }
                              return null;
                            },
                          ),
                          const Divider(color: AppTheme.darkBorder, height: 24),
                          const Text(
                            'Safaricom, Airtel & Telkom supported',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),

                    const SizedBox(height: 32),

                    // Send OTP button
                    NeonButton(
                      label: 'Send Verification Code',
                      onPressed: _isLoading ? null : _sendOtp,
                      isLoading: _isLoading,
                      color: _isDriver ? AppTheme.neonGreen : AppTheme.neonBlue,
                      icon: Icons.sms_rounded,
                    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),

                    const SizedBox(height: 24),

                    // Info text
                    Center(
                      child: Text(
                        'Standard SMS rates may apply',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ).animate(delay: 500.ms).fadeIn(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned(
      top: -100,
      right: -100,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              (_isDriver ? AppTheme.neonGreen : AppTheme.neonBlue)
                  .withOpacity(0.1),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}
