import 'package:electric_track/models/station.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses station connectors and sums available ports', () {
    final station = Station.fromJson({
      '_id': 'station-1',
      'name': 'City Center',
      'address': '1 Main Street',
      'lat': 12.9,
      'lng': 77.6,
      'connectors': [
        {'type': 'CCS2', 'powerKw': 50, 'available': 2, 'total': 3},
        {'type': 'Type 2', 'powerKw': 22, 'available': 1, 'total': 1},
      ],
      'pricePerKwh': 18,
      'status': 'open',
      'amenities': ['Cafe'],
    });

    expect(station.availablePorts, 3);
    expect(station.connectors.first.powerKw, 50);
    expect(station.amenities, ['Cafe']);
  });
}
