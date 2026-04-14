import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/models/trip_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/fare_calculator.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';
import '../../../../widgets/status_badge.dart';

/// Driver trip history screen
class DriverTripHistoryScreen extends StatelessWidget {
  const DriverTripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = MockData.customerTrips;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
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
                  const Text('Trip History',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: trips.length,
                itemBuilder: (context, index) {
                  final trip = trips[index];
                  return _DriverTripCard(trip: trip)
                      .animate(delay: Duration(milliseconds: 100 * index))
                      .fadeIn()
                      .slideY(begin: 0.2);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverTripCard extends StatelessWidget {
  final TripModel trip;
  const _DriverTripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDate(trip.createdAt),
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textMuted)),
              StatusBadge(status: trip.status.key),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person_rounded, color: AppTheme.neonBlue, size: 16),
              const SizedBox(width: 6),
              const Text('Alex Kamau',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
              const Spacer(),
              if (trip.status == TripStatus.completed)
                Text(FareCalculator.format(trip.fare),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${trip.pickupAddress} → ${trip.destinationAddress}',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.route_rounded, color: AppTheme.textMuted, size: 14),
              const SizedBox(width: 4),
              Text('${trip.distanceKm.toStringAsFixed(1)} km',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }
}
