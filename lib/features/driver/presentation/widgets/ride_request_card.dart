import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/fare_calculator.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Incoming ride request card shown to driver
class RideRequestCard extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const RideRequestCard({
    super.key,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<RideRequestCard> createState() => _RideRequestCardState();
}

class _RideRequestCardState extends State<RideRequestCard> {
  int _countdown = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        widget.onReject(); // Auto-reject on timeout
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fare = FareCalculator.calculate(8.2);

    return NeonGlassCard(
      glowColor: AppTheme.neonBlue,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'New Ride Request',
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 18,
                  fontWeight: FontWeight.w700, color: AppTheme.textPrimary,
                ),
              ),
              // Countdown timer
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.neonBlue, width: 2),
                ),
                child: Center(
                  child: Text(
                    '$_countdown',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700,
                      color: _countdown <= 10 ? AppTheme.error : AppTheme.neonBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Customer info
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.neonBlue.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.neonBlue.withOpacity(0.4)),
                ),
                child: const Center(
                  child: Text('A', style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.neonBlue)),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Alex Kamau', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, color: AppTheme.warning, size: 14),
                        SizedBox(width: 2),
                        Text('4.7 · 12 trips', style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              // Fare
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(FareCalculator.format(fare),
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
                  const Text('Estimated', style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppTheme.darkBorder, height: 1),
          const SizedBox(height: 16),

          // Route
          _routeRow(Icons.my_location_rounded, AppTheme.neonGreen, 'Westlands, Nairobi', 'Pickup'),
          const SizedBox(height: 12),
          _routeRow(Icons.flag_rounded, AppTheme.neonBlue, 'Industrial Area Garage', 'Destination'),

          const SizedBox(height: 16),

          // Distance & payment
          Row(
            children: [
              _chip(Icons.route_rounded, '8.2 km'),
              const SizedBox(width: 8),
              _chip(Icons.phone_android_rounded, 'M-Pesa'),
            ],
          ),

          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: NeonButton(
                  label: 'Reject',
                  onPressed: widget.onReject,
                  color: AppTheme.error,
                  outlined: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NeonButton(
                  label: 'Accept',
                  onPressed: widget.onAccept,
                  color: AppTheme.neonGreen,
                  icon: Icons.check_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _routeRow(IconData icon, Color color, String address, String label) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppTheme.textMuted)),
              Text(address, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 14),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
