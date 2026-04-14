import 'package:flutter/material.dart';
import '../../../../core/models/driver_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/status_badge.dart';

/// Horizontal scrollable driver card for nearby drivers
class DriverNearbyCard extends StatelessWidget {
  final DriverModel driver;
  final VoidCallback? onTap;

  const DriverNearbyCard({super.key, required this.driver, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeonGlassCard(
        glowColor: AppTheme.neonBlue,
        padding: const EdgeInsets.all(14),
        child: SizedBox(
          width: 160,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar + online indicator
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.neonBlue.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.neonBlue.withOpacity(0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            driver.name.substring(0, 1),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.neonBlue,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: driver.isOnline
                                ? AppTheme.neonGreen
                                : AppTheme.textMuted,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.darkCard,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Rating
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppTheme.warning,
                        size: 14,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        driver.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Name
              Text(
                driver.name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 2),

              // Vehicle type
              Text(
                driver.vehicleType,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Distance
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppTheme.neonBlue,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${driver.distanceKm.toStringAsFixed(1)} km away',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppTheme.neonBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
