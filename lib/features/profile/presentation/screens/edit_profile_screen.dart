import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Edit Profile Screen
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authStateProvider);
    _nameController.text = auth.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppTheme.neonGreen,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text('Edit Profile',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                          fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Avatar with edit button
                      Stack(
                        children: [
                          Container(
                            width: 100, height: 100,
                            decoration: BoxDecoration(
                              color: (isDriver ? AppTheme.neonGreen : AppTheme.neonBlue)
                                  .withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: (isDriver ? AppTheme.neonGreen : AppTheme.neonBlue)
                                    .withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                auth.name?.substring(0, 1).toUpperCase() ?? 'T',
                                style: TextStyle(
                                  fontFamily: 'Poppins', fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  color: isDriver ? AppTheme.neonGreen : AppTheme.neonBlue,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Photo upload coming soon')),
                                );
                              },
                              child: Container(
                                width: 32, height: 32,
                                decoration: BoxDecoration(
                                  color: AppTheme.neonBlue,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.neonBlue.withOpacity(0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: AppTheme.darkBg, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ).animate(delay: 100.ms).scale(),

                      const SizedBox(height: 32),

                      // Full Name
                      _buildTextField(
                        controller: _nameController,
                        label: 'Full Name',
                        hint: 'Enter your full name',
                        icon: Icons.person_rounded,
                        validator: (v) => v!.isEmpty ? 'Name is required' : null,
                      ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),

                      const SizedBox(height: 16),

                      // Phone (read-only)
                      _buildTextField(
                        controller: TextEditingController(text: auth.phone),
                        label: 'Phone Number',
                        hint: auth.phone ?? '',
                        icon: Icons.phone_rounded,
                        enabled: false,
                      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

                      const SizedBox(height: 16),

                      // Email
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email (Optional)',
                        hint: 'your.email@example.com',
                        icon: Icons.email_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2),

                      const SizedBox(height: 32),

                      // Save button
                      NeonButton(
                        label: 'Save Changes',
                        onPressed: _isLoading ? null : _saveProfile,
                        isLoading: _isLoading,
                        icon: Icons.check_rounded,
                        color: isDriver ? AppTheme.neonGreen : AppTheme.neonBlue,
                      ).animate(delay: 300.ms).fadeIn(),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: enabled,
      style: TextStyle(
        fontFamily: 'Poppins', fontSize: 14,
        color: enabled ? AppTheme.textPrimary : AppTheme.textMuted,
      ),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textMuted, size: 20),
      ),
    );
  }
}
