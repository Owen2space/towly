/// App-wide constants for Towly
class AppConstants {
  AppConstants._();

  // ── Pricing (KES) ─────────────────────────────────────────────────────────
  static const double baseFare = 500.0;       // Base fare in KES
  static const double pricePerKm = 150.0;     // KES per km
  static const double minimumFare = 800.0;    // Minimum trip fare
  static const double serviceFee = 50.0;      // Platform service fee

  // ── Map ───────────────────────────────────────────────────────────────────
  // Default center: Nairobi, Kenya
  static const double defaultLat = -1.2921;
  static const double defaultLng = 36.8219;
  static const double defaultZoom = 14.0;

  // ── Timeouts ──────────────────────────────────────────────────────────────
  static const int otpLength = 6;
  static const int otpResendSeconds = 60;
  static const int driverSearchRadiusKm = 10;

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'Towly';
  static const String appTagline = 'Towing, Simplified.';
  static const String supportPhone = '+254 700 000 000';
  static const String currency = 'KES';

  // ── Trip Status Labels ────────────────────────────────────────────────────
  static const Map<String, String> tripStatusLabels = {
    'searching': 'Searching for driver...',
    'assigned': 'Driver Assigned',
    'on_the_way': 'Driver On the Way',
    'arrived': 'Driver Arrived',
    'in_progress': 'Trip In Progress',
    'completed': 'Trip Completed',
    'cancelled': 'Trip Cancelled',
  };
}

/// Kenyan phone number prefixes
class KenyaPhonePrefixes {
  static const List<String> safaricom = ['07', '01'];
  static const List<String> airtel = ['073', '074', '075', '076'];
  static const List<String> telkom = ['077'];
  static const String countryCode = '+254';
}
