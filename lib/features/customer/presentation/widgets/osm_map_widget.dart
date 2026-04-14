import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/models/driver_model.dart';
import '../../../../core/theme/app_theme.dart';

/// OpenStreetMap widget - 100% FREE alternative to Google Maps
/// No API key required, no billing, unlimited usage!
class OSMMapWidget extends StatefulWidget {
  final List<DriverModel> nearbyDrivers;
  final Function(LatLng)? onMapTap;
  final LatLng? destination;
  final bool showRoute;

  const OSMMapWidget({
    super.key,
    this.nearbyDrivers = const [],
    this.onMapTap,
    this.destination,
    this.showRoute = false,
  });

  @override
  State<OSMMapWidget> createState() => OSMMapWidgetState();
}

class OSMMapWidgetState extends State<OSMMapWidget> {
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLoading = true;

  // Nairobi default location (Westlands)
  static const LatLng _defaultLocation = LatLng(-1.2674, 36.8070);

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void didUpdateWidget(OSMMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nearbyDrivers != widget.nearbyDrivers) {
      setState(() {});
    }
  }

  /// Initialize map with user location
  Future<void> _initializeMap() async {
    try {
      final position = await _getCurrentLocation();
      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _isLoading = false;
        });
      }
    } catch (e) {
      // Use default location if permission denied
      if (mounted) {
        setState(() {
          _currentLocation = _defaultLocation;
          _isLoading = false;
        });
      }
    }
  }

  /// Get current location with permission handling
  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Animate camera to user location
  void animateToUserLocation() {
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 15);
    }
  }

  /// Build markers for map
  List<Marker> _buildMarkers() {
    List<Marker> markers = [];

    // User location marker (Uber-style blue pulse)
    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: _currentLocation!,
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulsing outer circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.neonBlue.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
              ).animate(onPlay: (controller) => controller.repeat())
                .fadeIn(duration: 1000.ms)
                .scale(begin: const Offset(0.5, 0.5), end: const Offset(1.2, 1.2), duration: 1500.ms),
              
              // Inner circle
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.neonBlue.withOpacity(0.3),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.neonBlue, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonBlue.withOpacity(0.6),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Destination marker
    if (widget.destination != null) {
      markers.add(
        Marker(
          point: widget.destination!,
          width: 50,
          height: 50,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Driver markers (Uber-style tow truck avatars)
    for (final driver in widget.nearbyDrivers) {
      markers.add(
        Marker(
          point: LatLng(driver.lat, driver.lng),
          width: 70,
          height: 70,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Shadow/glow effect
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.neonGreen.withOpacity(0.2),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonGreen.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              
              // Tow truck avatar (Uber-style)
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.neonGreen, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.local_shipping,
                    color: AppTheme.neonGreen,
                    size: 24,
                  ),
                ),
              ),
              
              // Driver name label (appears below)
              Positioned(
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    driver.name.split(' ').first, // First name only
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ).animate(delay: Duration(milliseconds: 100 * widget.nearbyDrivers.indexOf(driver)))
            .fadeIn(duration: 400.ms)
            .scale(begin: const Offset(0, 0), end: const Offset(1, 1)),
        ),
      );
    }

    return markers;
  }

  /// Build polyline for route
  List<Polyline> _buildPolylines() {
    if (!widget.showRoute ||
        _currentLocation == null ||
        widget.destination == null) {
      return [];
    }

    return [
      Polyline(
        points: [_currentLocation!, widget.destination!],
        color: AppTheme.neonBlue,
        strokeWidth: 4,
        isDotted: true,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: const Color(0xFF0D1B2A),
        child: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.neonBlue,
          ),
        ),
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation ?? _defaultLocation,
        initialZoom: 15,
        minZoom: 3,
        maxZoom: 18,
        // Follow user location automatically
        onPositionChanged: (position, hasGesture) {
          // If user manually moved map, don't auto-follow
          if (!hasGesture && _currentLocation != null) {
            _mapController.move(_currentLocation!, 15);
          }
        },
        onTap: (tapPosition, point) {
          if (widget.onMapTap != null) {
            widget.onMapTap!(point);
          }
        },
      ),
      children: [
        // OpenStreetMap tiles (FREE!) - Colored version with better performance
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.towly',
          tileProvider: CancellableNetworkTileProvider(),  // Better web performance
        ),

        // Polylines (routes)
        PolylineLayer(
          polylines: _buildPolylines(),
        ),

        // Markers (user, drivers, destination)
        MarkerLayer(
          markers: _buildMarkers(),
        ),

        // Attribution (required by OpenStreetMap)
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              'OpenStreetMap',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
