import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../../core/models/driver_model.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';
import '../../../../widgets/skeleton_loader.dart';
import '../../../../widgets/offline_banner.dart';
import '../widgets/driver_nearby_card.dart';
import '../widgets/osm_map_widget.dart'; // FREE OpenStreetMap
// import '../widgets/real_map_widget.dart'; // Google Maps (requires billing)

/// Customer home screen — map + request tow button
/// 
/// Using OpenStreetMap (FREE) - No API key, no billing required!
/// To switch to Google Maps: uncomment real_map_widget.dart import
/// and change OSMMapWidget to RealMapWidget below
class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  bool _isLoadingDrivers = true;
  bool _showDriverList = false;
  List<DriverModel> _nearbyDrivers = [];
  Position? _currentPosition;
  String _currentAddress = 'Getting location...';
  final GlobalKey<OSMMapWidgetState> _mapKey = GlobalKey();
  bool _isOnline = true;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    _listenToConnectivity();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  /// Listen to connectivity changes
  void _listenToConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      final isOnline = result != ConnectivityResult.none;
      if (mounted && isOnline != _isOnline) {
        setState(() {
          _isOnline = isOnline;
        });
        
        // Reload data when connection restored
        if (isOnline && _currentPosition != null) {
          _loadNearbyDrivers(_currentPosition!.latitude, _currentPosition!.longitude);
        }
      }
    });
  }

  /// Initialize location and load nearby drivers
  Future<void> _initializeLocation() async {
    try {
      // Get REAL user location (GPS)
      final position = await LocationService.getCurrentPosition();
      
      if (position != null && mounted) {
        setState(() {
          _currentPosition = position;
        });

        // Get real address from coordinates
        final address = await LocationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (mounted) {
          setState(() {
            _currentAddress = address;
          });
        }

        // Load nearby drivers from API using REAL location
        await _loadNearbyDrivers(position.latitude, position.longitude);
        
        // Start real-time location updates
        _startLocationTracking();
      } else {
        // Fallback to Nairobi if GPS fails
        if (mounted) {
          setState(() {
            _currentAddress = 'Westlands, Nairobi, Kenya';
            _isLoadingDrivers = false;
          });
        }
      }
    } catch (e) {
      print('Error initializing location: $e');
      // Fallback to Nairobi
      if (mounted) {
        setState(() {
          _currentAddress = 'Westlands, Nairobi, Kenya';
          _isLoadingDrivers = false;
        });
      }
    }
  }

  /// Start real-time location tracking (like Uber)
  void _startLocationTracking() {
    // Update location every 10 seconds
    Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }

      try {
        final position = await LocationService.getCurrentPosition();
        if (position != null && mounted) {
          setState(() {
            _currentPosition = position;
          });

          // Reload nearby drivers with new location
          await _loadNearbyDrivers(position.latitude, position.longitude);
        }
      } catch (e) {
        print('Error updating location: $e');
      }
    });
  }

  /// Load nearby drivers from API
  Future<void> _loadNearbyDrivers(double lat, double lng) async {
    try {
      final drivers = await ApiService.getNearbyDrivers(
        lat: lat,
        lng: lng,
        radius: 10.0,
      );
      if (mounted) {
        setState(() {
          _nearbyDrivers = drivers;
          _isLoadingDrivers = false;
          _showDriverList = true;
        });
      }
    } catch (e) {
      print('Error loading drivers: $e');
      // Fallback to empty list on error
      if (mounted) {
        setState(() {
          _nearbyDrivers = [];
          _isLoadingDrivers = false;
          _showDriverList = true;
        });
      }
    }
  }

  /// Refresh location and drivers
  Future<void> _refreshLocation() async {
    setState(() {
      _isLoadingDrivers = true;
    });
    await _initializeLocation();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        children: [
          // ── Full-screen map ──────────────────────────────────────────────
          // Using FREE OpenStreetMap (no API key, no billing!)
          OSMMapWidget(
            key: _mapKey,
            nearbyDrivers: _nearbyDrivers,
          ),

          // ── Offline banner ───────────────────────────────────────────────
          if (!_isOnline)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OfflineBanner(
                onRetry: () async {
                  final result = await Connectivity().checkConnectivity();
                  if (mounted) {
                    setState(() {
                      _isOnline = result != ConnectivityResult.none;
                    });
                  }
                },
              ),
            ),

          // ── Top overlay ─────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildTopBar(auth),
                ],
              ),
            ),
          ),

          // ── Bottom sheet overlay ─────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomSheet(),
          ),

          // ── Floating action buttons ──────────────────────────────────────
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.35, // Responsive positioning
            child: _buildFloatingActions(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(AuthState auth) {
    return Row(
      children: [
        // Location pill
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 14,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.neonGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonGreen,
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _currentAddress,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.textSecondary,
                  size: 18,
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.3),

        const SizedBox(width: 10),

        // Profile avatar
        GestureDetector(
          onTap: () => context.push(AppRoutes.profile),
          child: GlassContainer(
            width: 48,
            height: 48,
            padding: EdgeInsets.zero,
            borderRadius: 14,
            child: Center(
              child: Text(
                auth.name?.substring(0, 1).toUpperCase() ?? 'T',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.neonBlue,
                ),
              ),
            ),
          ),
        ).animate(delay: 100.ms).fadeIn(),
      ],
    );
  }

  Widget _buildBottomSheet() {
    return GlassContainer(
      borderRadius: 28,
      blur: 20,
      backgroundColor: AppTheme.darkSurface.withOpacity(0.95),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.darkBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 20),

          // Request tow button
          NeonButton(
            label: 'Request Tow Truck',
            icon: Icons.local_shipping_rounded,
            onPressed: () => context.push(AppRoutes.booking),
            color: AppTheme.neonBlue,
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 20),

          // Nearby drivers section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Nearby Drivers',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.neonGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_nearbyDrivers.length} online',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.neonGreen,
                  ),
                ),
              ),
            ],
          ).animate(delay: 100.ms).fadeIn(),

          const SizedBox(height: 12),

          // Driver list
          if (_isLoadingDrivers)
            Column(
              children: List.generate(
                2,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: DriverCardSkeleton(),
                ),
              ),
            )
          else if (_nearbyDrivers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 48,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No drivers nearby',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _refreshLocation,
                    child: const Text(
                      'Refresh',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppTheme.neonBlue,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _nearbyDrivers.length,
                itemBuilder: (context, index) {
                  return DriverNearbyCard(
                    driver: _nearbyDrivers[index],
                  ).animate(delay: Duration(milliseconds: 100 * index)).fadeIn().slideX(begin: 0.3);
                },
              ),
            ),
        ],
      ),
    ).animate().slideY(begin: 1.0, end: 0, duration: 500.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildFloatingActions() {
    return Column(
      children: [
        // My location button
        NeonIconButton(
          icon: Icons.my_location_rounded,
          color: AppTheme.neonBlue,
          onPressed: () {
            _mapKey.currentState?.animateToUserLocation();
          },
        ).animate(delay: 300.ms).fadeIn().scale(),

        const SizedBox(height: 12),

        // Trip history button
        NeonIconButton(
          icon: Icons.history_rounded,
          color: AppTheme.textSecondary,
          onPressed: () => context.push(AppRoutes.tripHistory),
        ).animate(delay: 400.ms).fadeIn().scale(),
      ],
    );
  }
}
