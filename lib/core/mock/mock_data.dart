import '../models/driver_model.dart';
import '../models/trip_model.dart';

/// Mock data for Towly MVP — replace with real API/Firebase calls
class MockData {
  MockData._();

  // ── Mock Drivers (around Nairobi) ─────────────────────────────────────────
  static final List<DriverModel> drivers = [
    const DriverModel(
      id: 'drv_001',
      name: 'James Mwangi',
      phone: '+254 712 345 678',
      vehicleType: 'Flatbed Tow Truck',
      vehiclePlate: 'KCA 123A',
      vehicleModel: 'Isuzu FRR 2020',
      rating: 4.8,
      totalTrips: 234,
      distanceKm: 1.2,
      isOnline: true,
      lat: -1.2850,
      lng: 36.8200,
    ),
    const DriverModel(
      id: 'drv_002',
      name: 'Peter Kamau',
      phone: '+254 723 456 789',
      vehicleType: 'Wheel-Lift Tow Truck',
      vehiclePlate: 'KCB 456B',
      vehicleModel: 'Mitsubishi Canter 2019',
      rating: 4.6,
      totalTrips: 189,
      distanceKm: 2.4,
      isOnline: true,
      lat: -1.2980,
      lng: 36.8300,
    ),
    const DriverModel(
      id: 'drv_003',
      name: 'Samuel Ochieng',
      phone: '+254 734 567 890',
      vehicleType: 'Integrated Tow Truck',
      vehiclePlate: 'KCC 789C',
      vehicleModel: 'Toyota Dyna 2021',
      rating: 4.9,
      totalTrips: 312,
      distanceKm: 3.1,
      isOnline: true,
      lat: -1.2750,
      lng: 36.8150,
    ),
    const DriverModel(
      id: 'drv_004',
      name: 'David Njoroge',
      phone: '+254 745 678 901',
      vehicleType: 'Flatbed Tow Truck',
      vehiclePlate: 'KCD 012D',
      vehicleModel: 'Isuzu NQR 2018',
      rating: 4.5,
      totalTrips: 156,
      distanceKm: 4.7,
      isOnline: false,
      lat: -1.3050,
      lng: 36.8400,
    ),
    const DriverModel(
      id: 'drv_005',
      name: 'Grace Wanjiku',
      phone: '+254 756 789 012',
      vehicleType: 'Wheel-Lift Tow Truck',
      vehiclePlate: 'KCE 345E',
      vehicleModel: 'Mitsubishi Fuso 2022',
      rating: 4.7,
      totalTrips: 278,
      distanceKm: 1.8,
      isOnline: true,
      lat: -1.2900,
      lng: 36.8250,
    ),
  ];

  // ── Mock Trip History ─────────────────────────────────────────────────────
  static final List<TripModel> customerTrips = [
    TripModel(
      id: 'trip_001',
      customerId: 'user_001',
      driverId: 'drv_001',
      pickupAddress: 'Westlands, Nairobi',
      destinationAddress: 'Industrial Area Garage, Nairobi',
      pickupLat: -1.2673,
      pickupLng: 36.8062,
      destinationLat: -1.3031,
      destinationLng: 36.8474,
      distanceKm: 8.2,
      fare: 1780.0,
      status: TripStatus.completed,
      paymentMethod: PaymentMethod.mpesa,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      completedAt: DateTime.now().subtract(const Duration(days: 2, hours: -1)),
      customerRating: 5.0,
    ),
    TripModel(
      id: 'trip_002',
      customerId: 'user_001',
      driverId: 'drv_003',
      pickupAddress: 'Karen, Nairobi',
      destinationAddress: 'Ngong Road Garage',
      pickupLat: -1.3192,
      pickupLng: 36.7128,
      destinationLat: -1.3000,
      destinationLng: 36.7800,
      distanceKm: 5.4,
      fare: 1310.0,
      status: TripStatus.completed,
      paymentMethod: PaymentMethod.cash,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      completedAt: DateTime.now().subtract(const Duration(days: 7, hours: -1)),
      customerRating: 4.0,
    ),
    TripModel(
      id: 'trip_003',
      customerId: 'user_001',
      driverId: 'drv_002',
      pickupAddress: 'Kilimani, Nairobi',
      destinationAddress: 'Mombasa Road Service Center',
      pickupLat: -1.2864,
      pickupLng: 36.7836,
      destinationLat: -1.3200,
      destinationLng: 36.8600,
      distanceKm: 12.1,
      fare: 2365.0,
      status: TripStatus.cancelled,
      paymentMethod: PaymentMethod.mpesa,
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
    ),
  ];

  // ── Mock Earnings Data ────────────────────────────────────────────────────
  static final List<Map<String, dynamic>> weeklyEarnings = [
    {'day': 'Mon', 'amount': 3200.0, 'trips': 4},
    {'day': 'Tue', 'amount': 4500.0, 'trips': 6},
    {'day': 'Wed', 'amount': 2800.0, 'trips': 3},
    {'day': 'Thu', 'amount': 5100.0, 'trips': 7},
    {'day': 'Fri', 'amount': 6200.0, 'trips': 8},
    {'day': 'Sat', 'amount': 7800.0, 'trips': 10},
    {'day': 'Sun', 'amount': 4100.0, 'trips': 5},
  ];

  // ── Nearby Garages ────────────────────────────────────────────────────────
  static final List<Map<String, dynamic>> nearbyGarages = [
    {
      'name': 'Westlands Auto Garage',
      'address': 'Westlands, Nairobi',
      'distance': '1.2 km',
      'lat': -1.2673,
      'lng': 36.8062,
    },
    {
      'name': 'Industrial Area Service Center',
      'address': 'Industrial Area, Nairobi',
      'distance': '3.4 km',
      'lat': -1.3031,
      'lng': 36.8474,
    },
    {
      'name': 'Ngong Road Mechanics',
      'address': 'Ngong Road, Nairobi',
      'distance': '4.1 km',
      'lat': -1.3000,
      'lng': 36.7800,
    },
  ];
}
