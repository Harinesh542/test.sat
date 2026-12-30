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
  static const _allConnectors = 'All connectors';
  static const _allSpeeds = 'All speeds';
  static const _allCities = 'All cities';

  final _searchController = TextEditingController();
  late Future<List<Station>> _stations;
  String _query = '';
  String _connectorFilter = _allConnectors;
  String _speedFilter = _allSpeeds;
  String _cityFilter = _allCities;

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

  bool _matchesQuery(Station station) {
    if (_query.isEmpty) return true;
    final query = _query.toLowerCase();
    final coordinates = '${station.lat}, ${station.lng}'.toLowerCase();
    return station.name.toLowerCase().contains(query) ||
        station.address.toLowerCase().contains(query) ||
        station.city.toLowerCase().contains(query) ||
        station.lat.toString().contains(query) ||
        station.lng.toString().contains(query) ||
        coordinates.contains(query);
  }

  bool _matchesConnector(Station station) {
    if (_connectorFilter == _allConnectors) return true;

    return station.connectors.any((connector) {
      final type = connector.type.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9]'),
        '',
      );
      switch (_connectorFilter) {
        case 'Type 2':
          return type == 'type2';
        case 'CCS':
          return type.startsWith('ccs');
        case 'CHAdeMO':
          return type.startsWith('chademo');
        default:
          return true;
      }
    });
  }

  bool _matchesSpeed(Station station) {
    if (_speedFilter == _allSpeeds) return true;
    return station.connectors.any((connector) {
      final power = connector.powerKw;
      switch (_speedFilter) {
        case 'Slow (up to 7 kW)':
          return power <= 7;
        case 'Fast (7-22 kW)':
          return power > 7 && power <= 22;
        case 'Rapid (over 22 kW)':
          return power > 22;
        default:
          return true;
      }
    });
  }

  bool _matchesCity(Station station) =>
      _cityFilter == _allCities ||
      station.city.toLowerCase() == _cityFilter.toLowerCase();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a station')),
      body: FutureBuilder<List<Station>>(
        future: _stations,
        builder: (context, snapshot) {
          final stations = snapshot.data ?? const <Station>[];
          final cities = stations
              .map((station) => station.city)
              .where((city) => city.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
          final matches = stations
              .where(
                (station) =>
                    _matchesQuery(station) &&
                    _matchesConnector(station) &&
                    _matchesSpeed(station) &&
                    _matchesCity(station),
              )
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
              if (snapshot.hasData && cities.isNotEmpty)
                _buildFilters(cities),
              Expanded(child: _buildResults(snapshot, matches)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters(List<String> cities) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('connector-filter'),
                  initialValue: _connectorFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Connector'),
                  items: const [
                    DropdownMenuItem(
                      value: _allConnectors,
                      child: Text(_allConnectors),
                    ),
                    DropdownMenuItem(value: 'Type 2', child: Text('Type 2')),
                    DropdownMenuItem(value: 'CCS', child: Text('CCS')),
                    DropdownMenuItem(
                      value: 'CHAdeMO',
                      child: Text('CHAdeMO'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _connectorFilter = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('speed-filter'),
                  initialValue: _speedFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Speed'),
                  items: const [
                    DropdownMenuItem(
                      value: _allSpeeds,
                      child: Text(_allSpeeds),
                    ),
                    DropdownMenuItem(
                      value: 'Slow (up to 7 kW)',
                      child: Text('Slow (up to 7 kW)'),
                    ),
                    DropdownMenuItem(
                      value: 'Fast (7-22 kW)',
                      child: Text('Fast (7-22 kW)'),
                    ),
                    DropdownMenuItem(
                      value: 'Rapid (over 22 kW)',
                      child: Text('Rapid (over 22 kW)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _speedFilter = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: const ValueKey('city-filter'),
            initialValue: _cityFilter,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'City',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            items: [
              const DropdownMenuItem(
                value: _allCities,
                child: Text(_allCities),
              ),
              ...cities.map(
                (city) => DropdownMenuItem(value: city, child: Text(city)),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _cityFilter = value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResults(
    AsyncSnapshot<List<Station>> snapshot,
    List<Station> matches,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load stations.'),
            TextButton(onPressed: _retry, child: const Text('Try again')),
          ],
        ),
      );
    }

    final hasFilters = _query.isNotEmpty ||
        _connectorFilter != _allConnectors ||
        _speedFilter != _allSpeeds ||
        _cityFilter != _allCities;
    if (!hasFilters) {
      return const Center(
        child: Text('Search or choose filters to find a station.'),
      );
    }
    if (matches.isEmpty) {
      return const Center(child: Text('No matching stations found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: matches.length,
      itemBuilder: (context, index) => StationCard(station: matches[index]),
    );
  }
}
