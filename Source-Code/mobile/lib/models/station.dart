class Station {
  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.connectors,
    required this.pricePerKwh,
    required this.openingHours,
    required this.status,
    required this.amenities,
    required this.userNotes,
  });

  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final List<StationConnector> connectors;
  final double pricePerKwh;
  final String openingHours;
  final String status;
  final List<String> amenities;
  final List<String> userNotes;

  int get availablePorts =>
      connectors.fold(0, (total, connector) => total + connector.available);

  String get city {
    final addressParts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return addressParts.length > 1 ? addressParts.last : '';
  }

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['_id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      connectors: (json['connectors'] as List<dynamic>)
          .map(
            (connector) => StationConnector.fromJson(
              Map<String, dynamic>.from(connector as Map),
            ),
          )
          .toList(),
      pricePerKwh: (json['pricePerKwh'] as num).toDouble(),
      openingHours: json['openingHours'] as String? ?? 'Hours not provided',
      status: json['status'] as String,
      amenities: (json['amenities'] as List<dynamic>? ?? const [])
          .map((amenity) => amenity as String)
          .toList(),
      userNotes: (json['userNotes'] as List<dynamic>? ?? const [])
          .map((note) => note as String)
          .toList(),
    );
  }
}

class StationConnector {
  const StationConnector({
    required this.type,
    required this.powerKw,
    required this.available,
    required this.total,
  });

  final String type;
  final int powerKw;
  final int available;
  final int total;

  factory StationConnector.fromJson(Map<String, dynamic> json) {
    return StationConnector(
      type: json['type'] as String,
      powerKw: (json['powerKw'] as num).toInt(),
      available: (json['available'] as num).toInt(),
      total: (json['total'] as num).toInt(),
    );
  }
}
