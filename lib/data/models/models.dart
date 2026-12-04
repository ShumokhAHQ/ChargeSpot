enum UserRole { driver, administrator }

enum ChargerStatus { available, occupied, reserved, outOfService }

enum ReservationStatus { upcoming, completed, cancelled }

class Station {
  Station({
    required this.id,
    required this.name,
    required this.address,
    required this.distance,
    required this.price,
    required this.status,
    required this.lat,
    required this.lng,
    required this.description,
  });
  final String id, name, address, status, description;
  final double distance, price, lat, lng;
}

class Charger {
  Charger({
    required this.id,
    required this.stationId,
    required this.connector,
    required this.type,
    required this.price,
    required this.status,
  });
  final String id;
  String stationId, connector, type;
  final double price;
  ChargerStatus status;
}

class Reservation {
  Reservation({
    required this.id,
    required this.stationId,
    required this.chargerId,
    required this.date,
    required this.time,
    required this.status,
    required this.paid,
  });
  final String id, stationId, chargerId;
  String time;
  DateTime date;
  ReservationStatus status;
  bool paid;
}

class ChargingSession {
  ChargingSession({
    required this.id,
    required this.stationId,
    required this.chargerId,
    required this.date,
    required this.energy,
    required this.cost,
    required this.status,
  });
  final String id, stationId, chargerId, status;
  final DateTime date;
  final double energy, cost;
}
