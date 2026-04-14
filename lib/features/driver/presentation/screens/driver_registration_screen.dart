import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

class DriverRegistrationScreen extends ConsumerStatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  ConsumerState<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState
    extends ConsumerState<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _licenseController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _vehicleModelController = TextEditingController();

  String _selectedVehicleType = 'Flatbed Tow Truck';
  bool _isLoading = false;
  bool _idUploaded = false;
  bool _licenseUploaded = false;
  int _currentStep = 0;

  final List<String> _vehicleTypes = [
    'Flatbed Tow Truck',
    'Wheel-Lift Tow Truck',
    'Integrated Tow Truck',
    'Hook and Chain Tow Truck',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _licenseController.dispose();
    _vehiclePlateController.dispose();
    _vehicleModelController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    ref.read(authStateProvider.notifier).completeDriverRegistration();
    if (mounted) {
      setState(() => _isLoading = false);
      context.go(AppRoutes.driverDashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_rounded, color: AppTheme.neonGreen, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Driver Registration',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        Text('Complete your profile to start earning',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStepIndicator(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      if (_currentStep == 0) _buildPersonalInfoStep(),
                      if (_currentStep == 1) _buildVehicleInfoStep(),
                      if (_currentStep == 2) _buildDocumentsStep(),
                      const SizedBox(height: 24),
                      _buildNavigationButtons(),
                      const SizedBox(height: 24),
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

  Widget _buildStepIndicator() {
    final steps = ['Personal', 'Vehicle', 'Documents'];
    return Row(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final label = entry.value;
        final isActive = index == _currentStep;
        final isCompleted = index < _currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < steps.length - 1 ? 4 : 0),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isCompleted || isActive ? AppTheme.neonGreen : AppTheme.darkBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(label,
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? AppTheme.neonGreen : isCompleted ? AppTheme.textSecondary : AppTheme.textMuted,
                    )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personal Information',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
            .animate().fadeIn(),
        const SizedBox(height: 16),
        _buildTextField(controller: _nameController, label: 'Full Name', hint: 'e.g. James Mwangi', icon: Icons.person_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        _buildTextField(controller: _idController, label: 'National ID Number', hint: 'e.g. 12345678', icon: Icons.badge_rounded,
            keyboardType: TextInputType.number, validator: (v) => v!.length < 7 ? 'Enter valid ID number' : null),
        const SizedBox(height: 12),
        _buildTextField(controller: _licenseController, label: 'Driving License Number', hint: 'e.g. DL123456', icon: Icons.card_membership_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null),
      ],
    );
  }

  Widget _buildVehicleInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Vehicle Information',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
            .animate().fadeIn(),
        const SizedBox(height: 16),
        GlassContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vehicle Type', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 10),
              ..._vehicleTypes.map((type) {
                final isSelected = _selectedVehicleType == type;
                return GestureDetector(
                  onTap: () => setState(() => _selectedVehicleType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.neonGreen.withOpacity(0.1) : AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppTheme.neonGreen : AppTheme.darkBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.local_shipping_rounded, color: isSelected ? AppTheme.neonGreen : AppTheme.textMuted, size: 18),
                        const SizedBox(width: 10),
                        Text(type, style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                            color: isSelected ? AppTheme.neonGreen : AppTheme.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                        const Spacer(),
                        if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.neonGreen, size: 18),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildTextField(controller: _vehiclePlateController, label: 'Number Plate', hint: 'e.g. KCA 123A', icon: Icons.confirmation_number_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        _buildTextField(controller: _vehicleModelController, label: 'Vehicle Make & Model', hint: 'e.g. Isuzu FRR 2020', icon: Icons.directions_car_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null),
      ],
    );
  }

  Widget _buildDocumentsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Upload Documents',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
            .animate().fadeIn(),
        const SizedBox(height: 8),
        const Text('Upload clear photos of your documents',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppTheme.textSecondary))
            .animate(delay: 50.ms).fadeIn(),
        const SizedBox(height: 20),
        _buildDocumentUpload(title: 'National ID', subtitle: 'Front and back of your ID',
            icon: Icons.badge_rounded, isUploaded: _idUploaded, onTap: () => setState(() => _idUploaded = true)),
        const SizedBox(height: 12),
        _buildDocumentUpload(title: 'Driving License', subtitle: 'Valid driving license',
            icon: Icons.card_membership_rounded, isUploaded: _licenseUploaded, onTap: () => setState(() => _licenseUploaded = true)),
        const SizedBox(height: 20),
        GlassContainer(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: const [
              Icon(Icons.info_outline_rounded, color: AppTheme.neonBlue, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text('Documents are reviewed within 24 hours. You\'ll be notified once approved.',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary, height: 1.4)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentUpload({
    required String title, required String subtitle,
    required IconData icon, required bool isUploaded, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUploaded ? AppTheme.neonGreen.withOpacity(0.08) : AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isUploaded ? AppTheme.neonGreen : AppTheme.darkBorder, width: isUploaded ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: (isUploaded ? AppTheme.neonGreen : AppTheme.neonBlue).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(isUploaded ? Icons.check_rounded : icon,
                  color: isUploaded ? AppTheme.neonGreen : AppTheme.neonBlue, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  Text(isUploaded ? 'Uploaded successfully' : subtitle,
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: isUploaded ? AppTheme.neonGreen : AppTheme.textSecondary)),
                ],
              ),
            ),
            Icon(isUploaded ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                color: isUploaded ? AppTheme.neonGreen : AppTheme.textMuted, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, required String label,
    required String hint, required IconData icon,
    TextInputType? keyboardType, String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppTheme.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textMuted, size: 20),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    final isLastStep = _currentStep == 2;
    return Column(
      children: [
        NeonButton(
          label: isLastStep ? 'Submit Registration' : 'Continue',
          onPressed: _isLoading ? null : () {
            if (isLastStep) {
              _submit();
            } else {
              setState(() => _currentStep++);
            }
          },
          isLoading: _isLoading,
          color: AppTheme.neonGreen,
          icon: isLastStep ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
        ),
        if (_currentStep > 0) ...[
          const SizedBox(height: 12),
          NeonButton(
            label: 'Back',
            onPressed: () => setState(() => _currentStep--),
            color: AppTheme.textSecondary,
            outlined: true,
          ),
        ],
      ],
    );
  }
}
