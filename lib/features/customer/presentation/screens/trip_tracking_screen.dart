import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/models/driver_model.dart';
import '../../../../core/models/trip_model.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';
import '../../../../widgets/status_badge.dart';
import '../widgets/map_placeholder.dart';

/// Real-time trip tracking screen
class TripTrackingScreen extends StatefulWidget {
  const TripTrackingScreen({super.key});

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

class _TripTrackingScreenState extends State<TripTrackingScreen> {
  TripStatus _status = TripStatus.searching;
  DriverModel? _assignedDriver;
  Timer? _progressTimer;
  int _statusStep = 0;
  bool _showRatingDialog = false;
  double _selectedRating = 5.0;

  // Status progression for demo
  final List<TripStatus> _statusFlow = [
    TripStatus.searching,
    TripStatus.assigned,
    TripStatus.onTheWay,
    TripStatus.arrived,
    TripStatus.inProgress,
    TripStatus.completed,
  ];

  @override
  void initState() {
    super.initState();
    _startStatusProgression();
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  void _startStatusProgression() {
    // Simulate trip status updates
    _progressTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_statusStep < _statusFlow.length - 1) {
        setState(() {
          _statusStep++;
          _status = _statusFlow[_statusStep];
          if (_status == TripStatus.assigned) {
            _assignedDriver = MockData.drivers.first;
          }
          if (_status == TripStatus.completed) {
            timer.cancel();
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) setState(() => _showRatingDialog = true);
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        children: [
          // Map background
          const MapPlaceholder(),

          // Top status bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStatusBar(),
            ),
          ),

          // Bottom info panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildInfoPanel(),
          ),

          // Rating dialog overlay
          if (_showRatingDialog) _buildRatingOverlay(),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Column(
      children: [
        const SizedBox(height: 8),
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              NeonIconButton(
                icon: Icons.arrow_back_ios_rounded,
                onPressed: () => context.pop(),
                color: AppTheme.textSecondary,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _status.label,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (_assignedDriver != null)
                      Text(
                        'Driver: ${_assignedDriver!.name}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              StatusBadge(status: _status.key),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 12),

        // Progress steps
        _buildProgressSteps(),
      ],
    );
  }

  Widget _buildProgressSteps() {
    final steps = [
      ('Searching', Icons.search_rounded),
      ('Assigned', Icons.person_rounded),
      ('On Way', Icons.directions_car_rounded),
      ('Arrived', Icons.location_on_rounded),
      ('In Trip', Icons.local_shipping_rounded),
      ('Done', Icons.check_circle_rounded),
    ];

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isCompleted = index <= _statusStep;
          final isCurrent = index == _statusStep;

          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isCurrent ? 28 : 22,
                      height: isCurrent ? 28 : 22,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppTheme.neonBlue
                            : AppTheme.darkCard,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCompleted
                              ? AppTheme.neonBlue
                              : AppTheme.darkBorder,
                          width: isCurrent ? 2 : 1,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: AppTheme.neonBlue.withOpacity(0.4),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        step.$2,
                        size: isCurrent ? 14 : 11,
                        color: isCompleted
                            ? AppTheme.darkBg
                            : AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.$1,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 8,
                        color: isCompleted
                            ? AppTheme.neonBlue
                            : AppTheme.textMuted,
                        fontWeight: isCurrent
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                if (index < steps.length - 1)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 2,
                      color: index < _statusStep
                          ? AppTheme.neonBlue
                          : AppTheme.darkBorder,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    ).animate(delay: 100.ms).fadeIn();
  }

  Widget _buildInfoPanel() {
    if (_assignedDriver == null) {
      return _buildSearchingPanel();
    }
    return _buildDriverPanel();
  }

  Widget _buildSearchingPanel() {
    return GlassContainer(
      borderRadius: 28,
      blur: 20,
      backgroundColor: AppTheme.darkSurface.withOpacity(0.95),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.darkBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          // Animated searching indicator
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.neonBlue),
              backgroundColor: AppTheme.darkCard,
            ),
          ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
          const SizedBox(height: 16),
          const Text(
            'Finding nearest driver...',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This usually takes less than 2 minutes',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          NeonButton(
            label: 'Cancel Request',
            onPressed: () => context.pop(),
            color: AppTheme.error,
            outlined: true,
          ),
        ],
      ),
    ).animate().slideY(begin: 1.0, end: 0, duration: 400.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildDriverPanel() {
    final driver = _assignedDriver!;
    return GlassContainer(
      borderRadius: 28,
      blur: 20,
      backgroundColor: AppTheme.darkSurface.withOpacity(0.95),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.darkBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Driver info
          Row(
            children: [
              // Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.neonBlue.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.neonBlue.withOpacity(0.4)),
                ),
                child: Center(
                  child: Text(
                    driver.name.substring(0, 1),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.neonBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      driver.vehicleType,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppTheme.warning, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '${driver.rating} · ${driver.totalTrips} trips',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Call button
              NeonIconButton(
                icon: Icons.phone_rounded,
                color: AppTheme.neonGreen,
                onPressed: () {},
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppTheme.darkBorder, height: 1),
          const SizedBox(height: 16),

          // Vehicle info
          Row(
            children: [
              _infoChip(Icons.directions_car_rounded, driver.vehicleModel),
              const SizedBox(width: 8),
              _infoChip(Icons.confirmation_number_rounded, driver.vehiclePlate),
            ],
          ),

          const SizedBox(height: 16),

          // ETA
          NeonGlassCard(
            glowColor: AppTheme.neonBlue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, color: AppTheme.neonBlue, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _getEtaText(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  _status == TripStatus.completed ? 'KES 1,780' : '~8 min away',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.neonBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1.0, end: 0, duration: 400.ms, curve: Curves.easeOutCubic);
  }

  String _getEtaText() {
    switch (_status) {
      case TripStatus.assigned:
        return 'Driver heading to you';
      case TripStatus.onTheWay:
        return 'Driver on the way';
      case TripStatus.arrived:
        return 'Driver has arrived!';
      case TripStatus.inProgress:
        return 'Trip in progress';
      case TripStatus.completed:
        return 'Trip completed';
      default:
        return 'Calculating...';
    }
  }

  Widget _infoChip(IconData icon, String label) {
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
          Icon(icon, color: AppTheme.textSecondary, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: NeonGlassCard(
            glowColor: AppTheme.neonBlue,
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.neonGreen,
                  size: 56,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Trip Completed!',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'How was your experience\nwith James Mwangi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                // Star rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRating = index + 1.0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          index < _selectedRating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: AppTheme.warning,
                          size: 40,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                NeonButton(
                  label: 'Submit Rating',
                  onPressed: () {
                    setState(() => _showRatingDialog = false);
                    context.go(AppRoutes.customerHome);
                  },
                  color: AppTheme.neonBlue,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() => _showRatingDialog = false);
                    context.go(AppRoutes.customerHome);
                  },
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
        ),
      ),
    );
  }
}
