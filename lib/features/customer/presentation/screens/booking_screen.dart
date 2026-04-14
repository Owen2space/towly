import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/models/trip_model.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/fare_calculator.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Booking screen — destination input, fare estimate, payment selection
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _destinationController = TextEditingController();
  PaymentMethod _selectedPayment = PaymentMethod.mpesa;
  String? _selectedGarage;
  double _estimatedDistance = 0;
  double _estimatedFare = 0;
  bool _isSearching = false;
  bool _showFareBreakdown = false;

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  void _selectGarage(Map<String, dynamic> garage) {
    setState(() {
      _selectedGarage = garage['name'];
      _destinationController.text = garage['address'];
      // Simulate distance calculation
      _estimatedDistance = double.parse(
        garage['distance'].replaceAll(' km', ''),
      );
      _estimatedFare = FareCalculator.calculate(_estimatedDistance);
    });
  }

  void _calculateFare(String destination) {
    if (destination.isEmpty) {
      setState(() {
        _estimatedDistance = 0;
        _estimatedFare = 0;
      });
      return;
    }
    // Simulate distance for typed destination
    setState(() {
      _estimatedDistance = 6.5;
      _estimatedFare = FareCalculator.calculate(_estimatedDistance);
    });
  }

  Future<void> _confirmBooking() async {
    if (_destinationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a destination')),
      );
      return;
    }

    setState(() => _isSearching = true);
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isSearching = false);
      context.push(AppRoutes.tripTracking);
    }
  }

  @override
  Widget build(BuildContext context) {
    final breakdown = _estimatedFare > 0
        ? FareCalculator.breakdown(_estimatedDistance)
        : null;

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
                  const Text(
                    'Book a Tow',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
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

                    // Pickup location (auto-detected)
                    _buildLocationCard().animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),

                    const SizedBox(height: 12),

                    // Destination input
                    _buildDestinationInput().animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),

                    const SizedBox(height: 20),

                    // Nearby garages
                    const Text(
                      'Nearby Garages',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ).animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 10),

                    ...MockData.nearbyGarages.asMap().entries.map((entry) {
                      final garage = entry.value;
                      final isSelected = _selectedGarage == garage['name'];
                      return _GarageCard(
                        garage: garage,
                        isSelected: isSelected,
                        onTap: () => _selectGarage(garage),
                      ).animate(delay: Duration(milliseconds: 250 + entry.key * 80)).fadeIn().slideX(begin: 0.2);
                    }),

                    const SizedBox(height: 20),

                    // Fare estimate
                    if (_estimatedFare > 0) ...[
                      _buildFareCard(breakdown!).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: 20),
                    ],

                    // Payment method
                    _buildPaymentSelector().animate(delay: 300.ms).fadeIn(),

                    const SizedBox(height: 24),

                    // Confirm button
                    NeonButton(
                      label: _isSearching
                          ? 'Finding nearest driver...'
                          : 'Confirm Booking',
                      onPressed: _isSearching ? null : _confirmBooking,
                      isLoading: _isSearching,
                      icon: Icons.check_circle_rounded,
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

  Widget _buildLocationCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.neonGreen.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.my_location_rounded,
              color: AppTheme.neonGreen,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pickup Location',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Westlands, Nairobi (Current Location)',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.neonGreen,
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationInput() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.neonBlue.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: AppTheme.neonBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _destinationController,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Enter destination or garage',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: AppTheme.textMuted,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onChanged: _calculateFare,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFareCard(Map<String, double> breakdown) {
    return NeonGlassCard(
      glowColor: AppTheme.neonBlue,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimated Fare',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                FareCalculator.format(breakdown['total']!),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.neonBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.route_rounded,
                color: AppTheme.textMuted,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${_estimatedDistance.toStringAsFixed(1)} km',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showFareBreakdown = !_showFareBreakdown),
                child: Text(
                  _showFareBreakdown ? 'Hide breakdown' : 'View breakdown',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppTheme.neonBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (_showFareBreakdown) ...[
            const Divider(color: AppTheme.darkBorder, height: 20),
            _fareRow('Base fare', breakdown['base_fare']!),
            _fareRow(
              'Distance (${_estimatedDistance.toStringAsFixed(1)} km × KES ${AppConstants.pricePerKm.toInt()})',
              breakdown['distance_fare']!,
            ),
            _fareRow('Service fee', breakdown['service_fee']!),
            const Divider(color: AppTheme.darkBorder, height: 12),
            _fareRow('Total', breakdown['total']!, isTotal: true),
          ],
        ],
      ),
    );
  }

  Widget _fareRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: isTotal ? 13 : 12,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
              color: isTotal ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          Text(
            FareCalculator.format(amount),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: isTotal ? 13 : 12,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal ? AppTheme.neonBlue : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: PaymentMethod.values.map((method) {
            final isSelected = _selectedPayment == method;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedPayment = method),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.neonBlue.withOpacity(0.15)
                        : AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.neonBlue
                          : AppTheme.darkBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        method == PaymentMethod.mpesa
                            ? Icons.phone_android_rounded
                            : Icons.payments_rounded,
                        color: isSelected
                            ? AppTheme.neonBlue
                            : AppTheme.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        method.label,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppTheme.neonBlue
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _GarageCard extends StatelessWidget {
  final Map<String, dynamic> garage;
  final bool isSelected;
  final VoidCallback onTap;

  const _GarageCard({
    required this.garage,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.neonBlue.withOpacity(0.1)
              : AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.neonBlue : AppTheme.darkBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.neonBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.garage_rounded,
                color: AppTheme.neonBlue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    garage['name'],
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    garage['address'],
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              garage['distance'],
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.neonBlue,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.neonBlue,
                size: 18,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
