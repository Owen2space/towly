import '../constants/app_constants.dart';

/// Calculates towing fares based on distance
class FareCalculator {
  FareCalculator._();

  /// Calculate total fare for a given distance in km
  static double calculate(double distanceKm) {
    final distanceFare = distanceKm * AppConstants.pricePerKm;
    final total = AppConstants.baseFare + distanceFare + AppConstants.serviceFee;
    return total < AppConstants.minimumFare ? AppConstants.minimumFare : total;
  }

  /// Format fare as KES string
  static String format(double fare) {
    return 'KES ${fare.toStringAsFixed(0)}';
  }

  /// Get fare breakdown
  static Map<String, double> breakdown(double distanceKm) {
    final distanceFare = distanceKm * AppConstants.pricePerKm;
    final subtotal = AppConstants.baseFare + distanceFare;
    final total = subtotal + AppConstants.serviceFee;
    final finalTotal = total < AppConstants.minimumFare
        ? AppConstants.minimumFare
        : total;

    return {
      'base_fare': AppConstants.baseFare,
      'distance_fare': distanceFare,
      'service_fee': AppConstants.serviceFee,
      'total': finalTotal,
    };
  }

  /// Estimate distance between two lat/lng points (Haversine formula)
  static double estimateDistance(
    double lat1, double lng1,
    double lat2, double lng2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);

    final a = _sin2(dLat / 2) +
        _cos(_toRad(lat1)) * _cos(_toRad(lat2)) * _sin2(dLng / 2);
    final c = 2 * _asin(_sqrt(a));

    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * 3.141592653589793 / 180;
  static double _sin2(double x) => _sin(x) * _sin(x);
  static double _sin(double x) => x - x * x * x / 6 + x * x * x * x * x / 120;
  static double _cos(double x) => 1 - x * x / 2 + x * x * x * x / 24;
  static double _asin(double x) => x + x * x * x / 6;
  static double _sqrt(double x) {
    if (x <= 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 20; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }
}
