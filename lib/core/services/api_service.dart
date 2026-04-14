import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/driver_model.dart';
import '../models/trip_model.dart';

/// API Service for connecting to Flask backend
class ApiService {
  // Change this to your PC's IP address when testing on phone
  static const String baseUrl = 'http://localhost:5000/api/mobile';
  
  // For testing on iPhone/Android, use your PC's IP:
  // static const String baseUrl = 'http://192.168.254.1:5000/api/mobile';

  /// Login/Register user
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String role,
    String? name,
    String? email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'role': role,
          'name': name,
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error (login): $e');
      rethrow;
    }
  }

  /// Get nearby drivers
  static Future<List<DriverModel>> getNearbyDrivers({
    required double lat,
    required double lng,
    double radius = 10.0,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/drivers/nearby?lat=$lat&lng=$lng&radius=$radius'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List drivers = data['drivers'];
        return drivers.map((json) => DriverModel(
          id: json['id'].toString(),
          name: json['name'],
          phone: json['phone'],
          vehicleType: json['vehicle_type'] ?? '',
          vehiclePlate: json['vehicle_plate'] ?? '',
          vehicleModel: json['vehicle_model'] ?? '',
          rating: (json['rating'] as num).toDouble(),
          totalTrips: json['total_trips'],
          distanceKm: (json['distance_km'] as num).toDouble(),
          isOnline: true,
          lat: (json['lat'] as num).toDouble(),
          lng: (json['lng'] as num).toDouble(),
        )).toList();
      } else {
        throw Exception('Failed to load drivers');
      }
    } catch (e) {
      print('API Error (getNearbyDrivers): $e');
      rethrow;
    }
  }

  /// Create a new trip
  static Future<Map<String, dynamic>> createTrip({
    required int customerId,
    required String pickupAddress,
    required String destinationAddress,
    required double distanceKm,
    required double fare,
    String paymentMethod = 'cash',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/trips/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'customer_id': customerId,
          'pickup_address': pickupAddress,
          'destination_address': destinationAddress,
          'distance_km': distanceKm,
          'fare': fare,
          'payment_method': paymentMethod,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create trip');
      }
    } catch (e) {
      print('API Error (createTrip): $e');
      rethrow;
    }
  }

  /// Get trip details
  static Future<Map<String, dynamic>> getTrip(int tripId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/trips/$tripId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load trip');
      }
    } catch (e) {
      print('API Error (getTrip): $e');
      rethrow;
    }
  }

  /// Update trip status
  static Future<void> updateTripStatus({
    required int tripId,
    required String status,
    double? rating,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/trips/$tripId/update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'status': status,
          if (rating != null) 'rating': rating,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update trip');
      }
    } catch (e) {
      print('API Error (updateTripStatus): $e');
      rethrow;
    }
  }

  /// Update driver location (real-time)
  static Future<void> updateDriverLocation({
    required int driverId,
    required double lat,
    required double lng,
  }) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/driver/$driverId/location'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'lat': lat, 'lng': lng}),
      );
    } catch (e) {
      print('API Error (updateDriverLocation): $e');
      // Don't rethrow - location updates should fail silently
    }
  }

  /// Toggle driver online/offline
  static Future<bool> toggleDriverOnline({
    required int driverId,
    required bool isOnline,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/driver/$driverId/toggle-online'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'is_online': isOnline}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_online'];
      } else {
        throw Exception('Failed to toggle online status');
      }
    } catch (e) {
      print('API Error (toggleDriverOnline): $e');
      rethrow;
    }
  }
}
