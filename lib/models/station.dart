class Station {
  const Station({
    required this.name,
    required this.distanceKm,
    required this.availability,
    required this.powerKw,
  });

  final String name;
  final double distanceKm;
  final String availability;
  final int powerKw;
}
