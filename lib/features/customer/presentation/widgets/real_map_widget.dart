import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/models/driver_model.dart';
import '../../../../core/theme/app_theme.dart';

/// Real Google Maps widget with Uber-like features
/// - Shows user's current location
/// - Displays nearby drivers with custom markers
/// - Smooth camera animations
/// - Route polylines (when trip is active)
class RealMapWidget extends StatefulWidget {
  final List<DriverModel> nearbyDrivers;
  final Function(LatLng)? onMapTap;
  final LatLng? destination;
  final bool showRoute;

  const RealMapWidget({
    super.key,
    this.nearbyDrivers = const [],
    this.onMapTap,
    this.destination,
    this.showRoute = false,
  });

  @override
  State<RealMapWidget> createState() => RealMapWidgetState();
}

class RealMapWidgetState extends State<RealMapWidget> {
  GoogleMapController? _mapController;
  LatLng? _currentLocation;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  bool _isLoading = true;

  // Nairobi default location (Westlands)
  static const LatLng _defaultLocation = LatLng(-1.2674, 36.8070);

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void didUpdateWidget(RealMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nearbyDrivers != widget.nearbyDrivers) {
      _updateDriverMarkers();
    }
    if (oldWidget.destination != widget.destination && widget.showRoute) {
      _updateRoute();
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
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
        _updateMarkers();
      }
    } catch (e) {
      // Use default location if permission denied
      if (mounted) {
        setState(() {
          _currentLocation = _defaultLocation;
          _isLoading = false;
        });
        _updateMarkers();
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

  /// Update all markers (user + drivers)
  void _updateMarkers() {
    _markers.clear();

    // Add user location marker
    if (_currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: _currentLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    }

    // Add destination marker if provided
    if (widget.destination != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: widget.destination!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Destination'),
        ),
      );
    }

    _updateDriverMarkers();
  }

  /// Update driver markers
  void _updateDriverMarkers() {
    // Remove old driver markers
    _markers.removeWhere((m) => m.markerId.value.startsWith('driver_'));

    // Add new driver markers
    for (final driver in widget.nearbyDrivers) {
      _markers.add(
        Marker(
          markerId: MarkerId('driver_${driver.id}'),
          position: LatLng(driver.lat, driver.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: driver.name,
            snippet: '${driver.vehicleType} • ${driver.distanceKm.toStringAsFixed(1)} km away',
          ),
          rotation: 0, // Can be updated with driver heading
        ),
      );
    }

    if (mounted) setState(() {});
  }

  /// Update route polyline between current location and destination
  void _updateRoute() {
    _polylines.clear();

    if (_currentLocation != null && widget.destination != null) {
      // Simple straight line (in production, use Google Directions API)
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_currentLocation!, widget.destination!],
          color: AppTheme.neonBlue,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      );

      // Fit bounds to show entire route
      _fitBounds([_currentLocation!, widget.destination!]);
    }

    if (mounted) setState(() {});
  }

  /// Fit camera to show all points
  void _fitBounds(List<LatLng> points) {
    if (_mapController == null || points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  /// Animate camera to user location
  void animateToUserLocation() {
    if (_mapController != null && _currentLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentLocation!,
            zoom: 15,
            tilt: 0,
          ),
        ),
      );
    }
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

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _currentLocation ?? _defaultLocation,
        zoom: 14,
      ),
      onMapCreated: (controller) {
        _mapController = controller;
        // Apply dark map style
        _mapController!.setMapStyle(_darkMapStyle);
      },
      markers: _markers,
      polylines: _polylines,
      myLocationEnabled: true,
      myLocationButtonEnabled: false, // We'll use custom button
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      onTap: widget.onMapTap,
      padding: const EdgeInsets.only(
        top: 100,
        bottom: 300,
      ),
    );
  }

  /// Dark map style (Uber-like)
  static const String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#0d1b2a"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#8a9ba8"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#0d1b2a"}]
    },
    {
      "featureType": "administrative",
      "elementType": "geometry",
      "stylers": [{"color": "#1e3a5f"}]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [{"color": "#1a2f4a"}]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#6a7d8f"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [{"color": "#1e3a5f"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry.stroke",
      "stylers": [{"color": "#0f2030"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [{"color": "#2a4a6f"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#0a1929"}]
    }
  ]
  ''';
}
