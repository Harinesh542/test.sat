import 'package:flutter/material.dart';

import '../models/station.dart';

class StationDetailsScreen extends StatelessWidget {
  const StationDetailsScreen({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Station details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            station.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          _DetailsCard(
            children: [
              _DetailRow(
                icon: Icons.location_on_outlined,
                title: 'Full address',
                value: station.address,
              ),
              const Divider(height: 24),
              _DetailRow(
                icon: Icons.ev_station_outlined,
                title: 'Connectors and charging speed',
                value: station.connectors
                    .map(
                      (connector) =>
                          '${connector.type} · ${connector.powerKw} kW',
                    )
                    .join('\n'),
              ),
              const Divider(height: 24),
              _DetailRow(
                icon: Icons.payments_outlined,
                title: 'Price',
                value: '${station.pricePerKwh.toStringAsFixed(2)} per kWh',
              ),
              const Divider(height: 24),
              _DetailRow(
                icon: Icons.access_time,
                title: 'Opening hours',
                value: station.openingHours,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'User notes',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _DetailsCard(
            children: station.userNotes.isEmpty
                ? const [Text('No user notes yet.')]
                : station.userNotes
                      .map(
                        (note) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(child: Text(note)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}
