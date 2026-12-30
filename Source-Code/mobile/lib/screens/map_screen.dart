import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/station.dart';
import '../services/station_service.dart';
import 'station_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.loadStations});

  final Future<List<Station>> Function()? loadStations;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Future<List<Station>> _stations;

  @override
  void initState() {
    super.initState();
    _stations = widget.loadStations?.call() ?? StationService().fetchStations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Charging station map')),
      body: FutureBuilder<List<Station>>(
        future: _stations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load stations: ${snapshot.error}'),
            );
          }
          final stations = snapshot.data ?? const <Station>[];
          final markers = stations.map((station) {
            return Marker(
              markerId: MarkerId(station.id),
              position: LatLng(station.lat, station.lng),
              infoWindow: InfoWindow(
                title: station.name,
                snippet: station.address,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StationDetailsScreen(station: station),
                  ),
                ),
              ),
            );
          }).toSet();
          final initialPosition = stations.isEmpty
              ? const LatLng(12.9716, 77.5946)
              : LatLng(stations.first.lat, stations.first.lng);

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialPosition,
              zoom: 11,
            ),
            markers: markers,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
          );
        },
      ),
    );
  }
}
