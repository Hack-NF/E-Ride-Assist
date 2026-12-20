class Station {
  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.operationalStatus,
    required this.operatorName,
    required this.dataSource,
    this.lastUpdated,
    this.connectors = const [],
    this.chargingMethods = const [],
    this.powerKw,
    this.numberOfConnectors,
    this.pricing,
    this.openingHours,
    this.latitude,
    this.longitude,
    this.bookingSupported = false,
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final String operationalStatus; // Operational, Planned, Unknown, etc.
  final String operatorName;
  final String dataSource;
  final String? lastUpdated;
  final List<String> connectors;
  final List<String> chargingMethods;
  final int? powerKw;
  final int? numberOfConnectors;
  final String? pricing;
  final String? openingHours;
  final double? latitude;
  final double? longitude;
  final bool bookingSupported;

  String get statusLabel => operationalStatus;

  Station copyWith({
    String? name,
    String? address,
    double? distanceKm,
    String? operationalStatus,
    String? operatorName,
    String? dataSource,
    String? lastUpdated,
    List<String>? connectors,
    List<String>? chargingMethods,
    int? powerKw,
    int? numberOfConnectors,
    String? pricing,
    String? openingHours,
    double? latitude,
    double? longitude,
    bool? bookingSupported,
  }) {
    return Station(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      distanceKm: distanceKm ?? this.distanceKm,
      operationalStatus: operationalStatus ?? this.operationalStatus,
      operatorName: operatorName ?? this.operatorName,
      dataSource: dataSource ?? this.dataSource,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      connectors: connectors ?? this.connectors,
      chargingMethods: chargingMethods ?? this.chargingMethods,
      powerKw: powerKw ?? this.powerKw,
      numberOfConnectors: numberOfConnectors ?? this.numberOfConnectors,
      pricing: pricing ?? this.pricing,
      openingHours: openingHours ?? this.openingHours,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      bookingSupported: bookingSupported ?? this.bookingSupported,
    );
  }
}
