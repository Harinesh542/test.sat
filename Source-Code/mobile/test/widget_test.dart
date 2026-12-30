import 'package:electric_track/models/station.dart';
import 'package:electric_track/screens/home_screen.dart';
import 'package:electric_track/screens/login_screen.dart';
import 'package:electric_track/screens/search_screen.dart';
import 'package:electric_track/screens/station_details_screen.dart';
import 'package:flutter/material.dart';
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
    expect(station.openingHours, 'Hours not provided');
    expect(station.userNotes, isEmpty);
  });

  testWidgets('login opens the validated registration screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter your email.'), findsOneWidget);

    await tester.tap(find.text('New to Electric Track? Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Join Electric Track'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);

    final createButton = find.widgetWithText(FilledButton, 'Create account');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('home screen shows station sections and opens search', (
    tester,
  ) async {
    final station = Station.fromJson({
      '_id': 'station-1',
      'name': 'Central Charge',
      'address': 'Main Street',
      'lat': 12.9,
      'lng': 77.6,
      'connectors': [
        {'type': 'CCS2', 'powerKw': 50, 'available': 2, 'total': 3},
      ],
      'pricePerKwh': 18,
      'openingHours': '09:00-18:00',
      'status': 'open',
    });

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(loadStations: () async => [station])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Electric Track'), findsOneWidget);
    expect(find.text('Nearby charging stations'), findsOneWidget);
    expect(find.text('Popular stations'), findsOneWidget);
    expect(find.text('Central Charge'), findsNWidgets(2));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('Find a station'), findsOneWidget);
  });

  testWidgets('station search matches city and coordinates', (tester) async {
    final station = Station.fromJson({
      '_id': 'station-1',
      'name': 'Central Charge',
      'address': 'Main Street, Bengaluru',
      'lat': 12.9,
      'lng': 77.6,
      'connectors': [
        {'type': 'CCS2', 'powerKw': 50, 'available': 2, 'total': 3},
      ],
      'pricePerKwh': 18,
      'openingHours': '09:00-18:00',
      'status': 'open',
      'userNotes': ['Charger is easy to find.'],
    });

    await tester.pumpWidget(
      MaterialApp(home: SearchScreen(loadStations: () async => [station])),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Bengaluru');
    await tester.pumpAndSettle();
    expect(find.text('Central Charge'), findsOneWidget);
    expect(find.text('09:00-18:00'), findsOneWidget);
    expect(find.text('18.00 per kWh'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12.9, 77.6');
    await tester.pumpAndSettle();
    expect(find.text('Central Charge'), findsOneWidget);

    await tester.tap(find.text('Central Charge'));
    await tester.pumpAndSettle();
    expect(find.byType(StationDetailsScreen), findsOneWidget);
    expect(find.text('Full address'), findsOneWidget);
    expect(find.text('CCS2 · 50 kW'), findsOneWidget);
    expect(find.text('Charger is easy to find.'), findsOneWidget);
  });

  testWidgets('station filters match connector, speed, and city', (
    tester,
  ) async {
    Station makeStation({
      required String id,
      required String name,
      required String address,
      required String connector,
      required int power,
    }) {
      return Station.fromJson({
        '_id': id,
        'name': name,
        'address': address,
        'lat': 12.9,
        'lng': 77.6,
        'connectors': [
          {'type': connector, 'powerKw': power, 'available': 1, 'total': 1},
        ],
        'pricePerKwh': 18,
        'status': 'open',
      });
    }

    final stations = [
      makeStation(
        id: 'ccs',
        name: 'CCS Rapid',
        address: 'Main Road, Bengaluru',
        connector: 'CCS2',
        power: 50,
      ),
      makeStation(
        id: 'type2',
        name: 'Type 2 Slow',
        address: 'Lake Road, Chennai',
        connector: 'Type 2',
        power: 3,
      ),
      makeStation(
        id: 'chademo',
        name: 'CHAdeMO Fast',
        address: 'Park Road, Bengaluru',
        connector: 'CHAdeMO',
        power: 22,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(home: SearchScreen(loadStations: () async => stations)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('connector-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CCS').last);
    await tester.pumpAndSettle();
    expect(find.text('CCS Rapid'), findsOneWidget);
    expect(find.text('Type 2 Slow'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('speed-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rapid (over 22 kW)').last);
    await tester.pumpAndSettle();
    expect(find.text('CCS Rapid'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('city-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bengaluru').last);
    await tester.pumpAndSettle();
    expect(find.text('CCS Rapid'), findsOneWidget);
    expect(find.text('CHAdeMO Fast'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('connector-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Type 2').last);
    await tester.pumpAndSettle();
    expect(find.text('No matching stations found.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('speed-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All speeds').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('city-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All cities').last);
    await tester.pumpAndSettle();
    expect(find.text('Type 2 Slow'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('connector-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHAdeMO').last);
    await tester.pumpAndSettle();
    expect(find.text('CHAdeMO Fast'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('connector-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All connectors').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('speed-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Slow (<7 kW)').last);
    await tester.pumpAndSettle();
    expect(find.text('Type 2 Slow'), findsOneWidget);
    expect(find.text('CHAdeMO Fast'), findsNothing);
  });

  test('station model reads guest reviews', () {
    final station = Station.fromJson({
      '_id': 'station-reviews',
      'name': 'Review Station',
      'address': 'Main Road, Bengaluru',
      'lat': 12.9,
      'lng': 77.6,
      'connectors': [
        {'type': 'CCS2', 'powerKw': 50, 'available': 1, 'total': 1},
      ],
      'pricePerKwh': 18,
      'status': 'open',
      'reviews': [
        {
          '_id': 'review-1',
          'author': 'Guest',
          'rating': 4,
          'comment': 'Easy to use.',
          'createdAt': '2026-12-30T10:00:00.000Z',
        },
      ],
    });

    expect(station.reviews.single.author, 'Guest');
    expect(station.reviews.single.rating, 4);
    expect(station.reviews.single.comment, 'Easy to use.');
  });
}
