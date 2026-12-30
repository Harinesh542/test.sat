import 'package:flutter/material.dart';

import '../models/station.dart';
import '../services/station_service.dart';
import '../widgets/station_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.loadStations});

  final Future<List<Station>> Function()? loadStations;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  late Future<List<Station>> _stations;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _stations = _loadStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Station>> _loadStations() =>
      widget.loadStations?.call() ?? StationService().fetchStations();

  void _retry() {
    setState(() {
      _stations = _loadStations();
    });
  }

  bool _matches(Station station) {
    final query = _query.toLowerCase();
    final coordinates = '${station.lat}, ${station.lng}'.toLowerCase();

    return station.name.toLowerCase().contains(query) ||
        station.address.toLowerCase().contains(query) ||
        station.lat.toString().contains(query) ||
        station.lng.toString().contains(query) ||
        coordinates.contains(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a station')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Station, city, address or coordinates',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Station>>(
              future: _stations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load stations.'),
                        TextButton(
                          onPressed: _retry,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                if (_query.isEmpty) {
                  return const Center(
                    child: Text('Search by station name, city, or location.'),
                  );
                }

                final matches = (snapshot.data ?? [])
                    .where(_matches)
                    .toList();
                if (matches.isEmpty) {
                  return const Center(child: Text('No matching stations found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: matches.length,
                  itemBuilder: (context, index) =>
                      StationCard(station: matches[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
