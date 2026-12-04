import 'package:flutter/foundation.dart';
import 'package:chargespot/data/models/models.dart';

class AppStore extends ChangeNotifier {
  UserRole? currentRole;
  String driverName = 'Alex Morgan';
  String driverEmail = 'alex@example.com';
  String vehicle = 'Tesla Model 3';
  String plate = 'EV-2048';
  String connector = 'CCS';
  double battery = 75;

  final stations = <Station>[
    Station(
      id: 'S01',
      name: 'Central Green Hub',
      address: '120 Riverside Avenue',
      distance: 1.2,
      price: 0.42,
      status: 'Active',
      lat: 40.7128,
      lng: -74.0060,
      description: 'Fast charging in the heart of downtown.',
    ),
    Station(
      id: 'S02',
      name: 'Harbor Energy Point',
      address: '88 Seaport Boulevard',
      distance: 2.8,
      price: 0.38,
      status: 'Active',
      lat: 40.7061,
      lng: -74.0092,
      description: 'Convenient waterfront charging with 24/7 access.',
    ),
    Station(
      id: 'S03',
      name: 'Parkside Charge',
      address: '304 Meadow Lane',
      distance: 4.1,
      price: 0.35,
      status: 'Maintenance',
      lat: 40.7306,
      lng: -73.9905,
      description: 'Community charging close to shopping and parks.',
    ),
  ];

  final chargers = <Charger>[
    Charger(
      id: 'CS-101',
      stationId: 'S01',
      connector: 'CCS',
      type: 'DC',
      price: 0.42,
      status: ChargerStatus.available,
    ),
    Charger(
      id: 'CS-102',
      stationId: 'S01',
      connector: 'Type 2',
      type: 'AC',
      price: 0.32,
      status: ChargerStatus.occupied,
    ),
    Charger(
      id: 'CS-103',
      stationId: 'S01',
      connector: 'CHAdeMO',
      type: 'DC',
      price: 0.42,
      status: ChargerStatus.reserved,
    ),
    Charger(
      id: 'CS-201',
      stationId: 'S02',
      connector: 'CCS',
      type: 'DC',
      price: 0.38,
      status: ChargerStatus.available,
    ),
    Charger(
      id: 'CS-202',
      stationId: 'S02',
      connector: 'Type 2',
      type: 'AC',
      price: 0.29,
      status: ChargerStatus.available,
    ),
  ];

  final reservations = <Reservation>[
    Reservation(
      id: 'CH-24091',
      stationId: 'S01',
      chargerId: 'CS-101',
      date: DateTime.now().add(const Duration(days: 1)),
      time: '10:30 AM',
      status: ReservationStatus.upcoming,
      paid: true,
    ),
  ];

  final sessions = <ChargingSession>[
    ChargingSession(
      id: 'SES-901',
      stationId: 'S02',
      chargerId: 'CS-201',
      date: DateTime.now().subtract(const Duration(days: 3)),
      energy: 28.4,
      cost: 10.79,
      status: 'Completed',
    ),
    ChargingSession(
      id: 'SES-884',
      stationId: 'S01',
      chargerId: 'CS-101',
      date: DateTime.now().subtract(const Duration(days: 8)),
      energy: 35.2,
      cost: 14.78,
      status: 'Completed',
    ),
  ];

  void setRole(UserRole role) {
    currentRole = role;
    notifyListeners();
  }

  void authenticate({required String email, required String name}) {
    driverEmail = email;
    if (name.trim().isNotEmpty) driverName = name.trim();
    notifyListeners();
  }

  void logout() {
    currentRole = null;
    notifyListeners();
  }

  void refresh() => notifyListeners();

  bool isSlotAvailable(String chargerId, DateTime date, String time) =>
      !reservations.any(
        (r) =>
            r.chargerId == chargerId &&
            r.status != ReservationStatus.cancelled &&
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day &&
            r.time == time,
      );

  String createReservation(
    String stationId,
    String chargerId,
    DateTime date,
    String time,
  ) {
    if (!isSlotAvailable(chargerId, date, time)) {
      throw Exception('That charger is already reserved for this time.');
    }
    final id = 'CH-${24092 + reservations.length}';
    reservations.insert(
      0,
      Reservation(
        id: id,
        stationId: stationId,
        chargerId: chargerId,
        date: date,
        time: time,
        status: ReservationStatus.upcoming,
        paid: false,
      ),
    );
    notifyListeners();
    return id;
  }

  void cancelReservation(Reservation reservation) {
    reservation.status = ReservationStatus.cancelled;
    notifyListeners();
  }

  void modifyReservation(Reservation reservation, DateTime date, String time) {
    if (!isSlotAvailable(reservation.chargerId, date, time) &&
        !(reservation.date.year == date.year &&
            reservation.date.month == date.month &&
            reservation.date.day == date.day &&
            reservation.time == time)) {
      throw Exception('That charger slot is already reserved.');
    }
    reservation.date = date;
    reservation.time = time;
    notifyListeners();
  }

  Station stationById(String id) => stations.firstWhere((s) => s.id == id);
  Charger chargerById(String id) => chargers.firstWhere((c) => c.id == id);
}
