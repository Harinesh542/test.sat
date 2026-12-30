import 'package:flutter/material.dart';

import '../models/station.dart';
import '../services/station_service.dart';

class StationListScreen extends StatefulWidget {
  const StationListScreen({super.key});

  @override
  State<StationListScreen> createState() => _StationListScreenState();
}

class _StationListScreenState extends State<StationListScreen> {
  final _service = StationService();
  final _searchController = TextEditingController();
  late Future<List<Station>> _stationsFuture;
  String? _selectedConnector;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _stationsFuture = _service.fetchStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _stationsFuture = StationService().fetchStations();
    });
  }

  List<Station> _filterStations(List<Station> stations) {
    return stations.where((station) {
      final matchesSearch =
          _search.isEmpty ||
          station.name.toLowerCase().contains(_search.toLowerCase()) ||
          station.address.toLowerCase().contains(_search.toLowerCase());
      final matchesConnector =
          _selectedConnector == null ||
          station.connectors.any(
            (connector) => connector.type == _selectedConnector,
          );
      return matchesSearch && matchesConnector;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.bolt_rounded, color: Color(0xFF177A56)),
            SizedBox(width: 8),
            Text('Electric Track', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh stations',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Station>>(
          future: _stationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _MessageState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load stations',
                message: snapshot.error.toString(),
                actionLabel: 'Try again',
                onAction: _reload,
              );
            }

            final stations = snapshot.data ?? const <Station>[];
            final connectorTypes = stations
                .expand((station) => station.connectors)
                .map((connector) => connector.type)
                .toSet()
                .toList()
              ..sort();
            final filteredStations = _filterStations(stations);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find your next charge',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${stations.length} charging ${stations.length == 1 ? 'station' : 'stations'}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _search = value.trim()),
                        decoration: InputDecoration(
                          hintText: 'Search station or area',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      if (connectorTypes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String?>(
                          value: _selectedConnector,
                          decoration: InputDecoration(
                            labelText: 'Connector type',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('All connectors'),
                            ),
                            ...connectorTypes.map(
                              (type) => DropdownMenuItem<String?>(
                                value: type,
                                child: Text(type),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _selectedConnector = value),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: filteredStations.isEmpty
                      ? const _MessageState(
                          icon: Icons.ev_station_rounded,
                          title: 'No stations found',
                          message: 'Try another search, or check back later.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: filteredStations.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              _StationCard(station: filteredStations[index]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isOpen = station.status == 'open';
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.ev_station_rounded, color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        station.address,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: station.status, isOpen: isOpen),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: station.connectors.map((connector) {
                return Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.bolt, size: 16),
                  label: Text(
                    '${connector.type} · ${connector.powerKw} kW · '
                    '${connector.available}/${connector.total}',
                  ),
                );
              }).toList(),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Icon(Icons.payments_outlined, size: 18, color: colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  '${station.pricePerKwh.toStringAsFixed(2)} per kWh',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  '${station.availablePorts} available',
                  style: TextStyle(
                    color: station.availablePorts > 0 && isOpen
                        ? colorScheme.primary
                        : colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.isOpen});

  final String status;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? const Color(0xFF177A56) : Colors.blueGrey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status[0].toUpperCase() + status.substring(1),
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
