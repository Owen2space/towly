/// Trip status enum
enum TripStatus {
  searching,
  assigned,
  onTheWay,
  arrived,
  inProgress,
  completed,
  cancelled,
}

extension TripStatusExt on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.searching:
        return 'Searching for driver...';
      case TripStatus.assigned:
        return 'Driver Assigned';
      case TripStatus.onTheWay:
        return 'Driver On the Way';
      case TripStatus.arrived:
        return 'Driver Arrived';
      case TripStatus.inProgress:
        return 'Trip In Progress';
      case TripStatus.completed:
        return 'Trip Completed';
      case TripStatus.cancelled:
        return 'Trip Cancelled';
    }
  }

  String get key {
    switch (this) {
      case TripStatus.searching:
        return 'searching';
      case TripStatus.assigned:
        return 'assigned';
      case TripStatus.onTheWay:
        return 'on_the_way';
      case TripStatus.arrived:
        return 'arrived';
      case TripStatus.inProgress:
        return 'in_progress';
      case TripStatus.completed:
        return 'completed';
      case TripStatus.cancelled:
        return 'cancelled';
    }
  }

  int get step {
    switch (this) {
      case TripStatus.searching:
        return 0;
      case TripStatus.assigned:
        return 1;
      case TripStatus.onTheWay:
        return 2;
      case TripStatus.arrived:
        return 3;
      case TripStatus.inProgress:
        return 4;
      case TripStatus.completed:
        return 5;
      case TripStatus.cancelled:
        return -1;
    }
  }
}

/// Payment method
enum PaymentMethod { cash, mpesa }

extension PaymentMethodExt on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.mpesa:
        return 'M-Pesa';
    }
  }
}

/// Trip data model
class TripModel {
  final String id;
  final String customerId;
  final String? driverId;
  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destinationLat;
  final double destinationLng;
  final double distanceKm;
  final double fare;
  final TripStatus status;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;
  final double? customerRating;
  final String? customerNote;

  const TripModel({
    required this.id,
    required this.customerId,
    this.driverId,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.distanceKm,
    required this.fare,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.completedAt,
    this.customerRating,
    this.customerNote,
  });

  TripModel copyWith({
    String? driverId,
    TripStatus? status,
    DateTime? completedAt,
    double? customerRating,
    String? customerNote,
  }) {
    return TripModel(
      id: id,
      customerId: customerId,
      driverId: driverId ?? this.driverId,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      distanceKm: distanceKm,
      fare: fare,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
      customerRating: customerRating ?? this.customerRating,
      customerNote: customerNote ?? this.customerNote,
    );
  }
}
