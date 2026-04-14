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

/// Customer trip history screen
class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = MockData.customerTrips;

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
                    'Trip History',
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

            const SizedBox(height: 16),

            // Stats summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStatsSummary(trips).animate(delay: 100.ms).fadeIn(),
            ),

            const SizedBox(height: 16),

            // Trip list
            Expanded(
              child: trips.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: trips.length,
                      itemBuilder: (context, index) {
                        return _TripCard(trip: trips[index])
                            .animate(
                              delay: Duration(milliseconds: 150 + index * 80),
                            )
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

  Widget _buildStatsSummary(List<TripModel> trips) {
    final completed = trips.where((t) => t.status == TripStatus.completed).length;
    final totalSpent = trips
        .where((t) => t.status == TripStatus.completed)
        .fold(0.0, (sum, t) => sum + t.fare);

    return Row(
      children: [
        Expanded(
          child: NeonGlassCard(
            glowColor: AppTheme.neonBlue,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  '$completed',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.neonBlue,
                  ),
                ),
                const Text(
                  'Total Trips',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeonGlassCard(
            glowColor: AppTheme.neonGreen,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  FareCalculator.format(totalSpent),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.neonGreen,
                  ),
                ),
                const Text(
                  'Total Spent',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 64,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 16),
          const Text(
            'No trips yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your trip history will appear here',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  final TripModel trip;

  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final isCompleted = trip.status == TripStatus.completed;
    final isCancelled = trip.status == TripStatus.cancelled;

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(trip.createdAt),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
              StatusBadge(status: trip.status.key),
            ],
          ),

          const SizedBox(height: 12),

          // Route
          Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppTheme.neonGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 1.5,
                    height: 24,
                    color: AppTheme.darkBorder,
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppTheme.neonBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.pickupAddress,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      trip.destinationAddress,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: AppTheme.darkBorder, height: 1),
          const SizedBox(height: 12),

          // Footer
          Row(
            children: [
              // Distance
              Row(
                children: [
                  const Icon(Icons.route_rounded, color: AppTheme.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${trip.distanceKm.toStringAsFixed(1)} km',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Payment
              Row(
                children: [
                  Icon(
                    trip.paymentMethod == PaymentMethod.mpesa
                        ? Icons.phone_android_rounded
                        : Icons.payments_rounded,
                    color: AppTheme.textMuted,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trip.paymentMethod.label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Fare
              if (!isCancelled)
                Text(
                  FareCalculator.format(trip.fare),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
            ],
          ),

          // Rating
          if (isCompleted && trip.customerRating != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Your rating: ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
                ...List.generate(
                  trip.customerRating!.toInt(),
                  (_) => const Icon(Icons.star_rounded, color: AppTheme.warning, size: 14),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
