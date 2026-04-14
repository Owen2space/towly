/// Driver data model
class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String vehicleType;
  final String vehiclePlate;
  final String vehicleModel;
  final double rating;
  final int totalTrips;
  final double distanceKm;
  final bool isOnline;
  final double lat;
  final double lng;
  final String? avatarUrl;
  final String? idNumber;
  final String? licenseNumber;

  const DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicleType,
    required this.vehiclePlate,
    required this.vehicleModel,
    required this.rating,
    required this.totalTrips,
    required this.distanceKm,
    required this.isOnline,
    required this.lat,
    required this.lng,
    this.avatarUrl,
    this.idNumber,
    this.licenseNumber,
  });

  DriverModel copyWith({
    bool? isOnline,
    double? lat,
    double? lng,
    double? distanceKm,
  }) {
    return DriverModel(
      id: id,
      name: name,
      phone: phone,
      vehicleType: vehicleType,
      vehiclePlate: vehiclePlate,
      vehicleModel: vehicleModel,
      rating: rating,
      totalTrips: totalTrips,
      distanceKm: distanceKm ?? this.distanceKm,
      isOnline: isOnline ?? this.isOnline,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      avatarUrl: avatarUrl,
      idNumber: idNumber,
      licenseNumber: licenseNumber,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'vehicleType': vehicleType,
        'vehiclePlate': vehiclePlate,
        'vehicleModel': vehicleModel,
        'rating': rating,
        'totalTrips': totalTrips,
        'distanceKm': distanceKm,
        'isOnline': isOnline,
        'lat': lat,
        'lng': lng,
      };
}
