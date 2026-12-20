import '../models/station.dart';
import '../models/vehicle.dart';

class UserProfile {
  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.initials,
  });
  String name;
  String email;
  String phone;
  String? initials;
  String get computedInitials {
    if (initials != null && initials!.isNotEmpty) return initials!;
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'R';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class Booking {
  Booking({
    required this.id,
    required this.stationName,
    required this.stationAddress,
    required this.vehicleName,
    required this.date,
    required this.timeSlot,
    required this.status,
    this.checkInStatus = 'Not checked in',
  });
  final String id;
  final String stationName;
  final String stationAddress;
  final String vehicleName;
  final String date;
  final String timeSlot;
  String status; // Confirmed, Pending, Rejected, Cancelled, Completed, Expired
  String checkInStatus;
}

class TripRecord {
  const TripRecord({
    required this.id,
    required this.from,
    required this.to,
    required this.date,
    required this.distanceKm,
    required this.stationName,
  });
  final String id;
  final String from;
  final String to;
  final String date;
  final double distanceKm;
  final String stationName;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.dateTime,
    required this.category,
    this.read = false,
  });
  final String id;
  final String title;
  final String message;
  final String dateTime;
  final String category;
  bool read;
}

class StationReport {
  StationReport({
    required this.id,
    required this.stationName,
    required this.stationAddress,
    required this.category,
    required this.description,
    required this.submittedAt,
    this.status = 'Pending Review',
  });
  final String id;
  final String stationName;
  final String stationAddress;
  final String category;
  final String description;
  final String submittedAt;
  String status;
}

class AppStore {
  AppStore._();
  static final AppStore instance = AppStore._();

  final UserProfile profile = UserProfile(name: 'Rider', email: 'rider@example.com', phone: '+92 300 1234567');

  Vehicle? vehicle = const Vehicle(
    id: 'v1',
    type: 'Electric Bike',
    brand: 'Jolta',
    model: 'JE-70D',
    batteryCapacityKwh: 1.2,
    currentBatteryPercent: 78,
    batteryVoltage: 60,
    energyConsumptionWhPerKm: 18,
    maxRangeKm: 70,
    connectorRequirement: 'Standard 3-pin / Type 2 (as per station)',
    name: 'Jolta JE-70D',
  );

  final List<Station> stations = [
    const Station(
      id: 's1',
      name: 'Liberty EV Hub',
      address: 'Liberty Market, Gulberg III, Lahore',
      distanceKm: 1.2,
      operationalStatus: 'Operational',
      operatorName: 'Lahore EV Network (sample)',
      dataSource: 'Sample data (demo)',
      lastUpdated: '2026-05-10 09:30 AM',
      connectors: ['Type 2', 'Universal Socket'],
      chargingMethods: ['AC Level 2'],
      powerKw: 7,
      numberOfConnectors: 4,
      pricing: 'Paid - PKR 50/kWh (sample)',
      openingHours: '8:00 AM - 10:00 PM',
      latitude: 31.5103,
      longitude: 74.3441,
      bookingSupported: true,
    ),
    const Station(
      id: 's2',
      name: 'Gulberg Green Charge',
      address: 'Main Boulevard, Gulberg II, Lahore',
      distanceKm: 2.8,
      operationalStatus: 'Operational',
      operatorName: 'GreenCharge PK (sample)',
      dataSource: 'Sample data (demo)',
      lastUpdated: '2026-05-10 08:15 AM',
      connectors: ['Type 2'],
      chargingMethods: ['AC Level 2'],
      powerKw: 11,
      numberOfConnectors: 2,
      pricing: 'Free (sample)',
      openingHours: '24 Hours',
      latitude: 31.5204,
      longitude: 74.3587,
      bookingSupported: false,
    ),
    const Station(
      id: 's3',
      name: 'Johar Town E-Point',
      address: 'Near Emporium Mall, Johar Town, Lahore',
      distanceKm: 4.5,
      operationalStatus: 'Planned',
      operatorName: 'Unknown',
      dataSource: 'Sample data (demo)',
      lastUpdated: '2026-05-08 05:00 PM',
      connectors: ['CCS2', 'Type 2'],
      chargingMethods: ['DC Fast', 'AC Level 2'],
      powerKw: 22,
      numberOfConnectors: 6,
      pricing: 'Unknown',
      openingHours: 'Information not available',
      latitude: 31.4697,
      longitude: 74.2728,
      bookingSupported: true,
    ),
    const Station(
      id: 's4',
      name: 'Model Town Charge Spot',
      address: 'Model Town Link Road, Lahore',
      distanceKm: 6.1,
      operationalStatus: 'Unknown',
      operatorName: 'Community Station (sample)',
      dataSource: 'Sample data (demo)',
      lastUpdated: '2026-05-05 11:00 AM',
      connectors: ['Universal Socket'],
      chargingMethods: ['AC Level 1'],
      powerKw: 3,
      numberOfConnectors: 1,
      pricing: 'Paid - PKR 30/kWh (sample)',
      openingHours: '9:00 AM - 9:00 PM',
      latitude: 31.4833,
      longitude: 74.3256,
      bookingSupported: false,
    ),
  ];

  final List<Booking> bookings = [
    Booking(
      id: 'BK-10021',
      stationName: 'Liberty EV Hub',
      stationAddress: 'Liberty Market, Gulberg III, Lahore',
      vehicleName: 'Jolta JE-70D',
      date: '2026-05-12',
      timeSlot: '10:00 AM - 10:30 AM',
      status: 'Confirmed',
      checkInStatus: 'Not checked in',
    ),
    Booking(
      id: 'BK-10018',
      stationName: 'Johar Town E-Point',
      stationAddress: 'Near Emporium Mall, Johar Town, Lahore',
      vehicleName: 'Jolta JE-70D',
      date: '2026-05-02',
      timeSlot: '03:00 PM - 03:30 PM',
      status: 'Completed',
      checkInStatus: 'Checked in',
    ),
  ];

  final List<TripRecord> trips = [
    const TripRecord(id: 'T-01', from: 'DHA Phase 5, Lahore', to: 'Liberty EV Hub', date: '2026-05-09', distanceKm: 8.4, stationName: 'Liberty EV Hub'),
    const TripRecord(id: 'T-02', from: 'Johar Town, Lahore', to: 'Gulberg Green Charge', date: '2026-05-06', distanceKm: 12.1, stationName: 'Gulberg Green Charge'),
  ];

  final List<AppNotification> notifications = [
    AppNotification(id: 'n1', title: 'Booking Confirmed', message: 'Your booking BK-10021 at Liberty EV Hub is confirmed for 2026-05-12, 10:00 AM.', dateTime: '2026-05-10 09:35 AM', category: 'Booking Confirmation'),
    AppNotification(id: 'n2', title: 'Check-In Reminder', message: 'Remember to check in within 15 minutes of your booking time.', dateTime: '2026-05-10 09:36 AM', category: 'Check-In Reminder', read: true),
    AppNotification(id: 'n3', title: 'Station Report Update', message: 'Your report for Gulberg Green Charge was marked as Reviewed (sample).', dateTime: '2026-05-09 04:20 PM', category: 'Station Report Updates'),
  ];

  final List<StationReport> reports = [
    StationReport(id: 'R-2001', stationName: 'Gulberg Green Charge', stationAddress: 'Main Boulevard, Gulberg II, Lahore', category: 'Incorrect Station Information', description: 'Opening hours displayed differently on site.', submittedAt: '2026-05-09 02:10 PM', status: 'Reviewed'),
  ];

  void addBooking(Booking b) => bookings.insert(0, b);
  void addReport(StationReport r) => reports.insert(0, r);
  void addNotification(AppNotification n) => notifications.insert(0, n);
}
