import 'package:flutter/material.dart';

import '../models/station.dart';

class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = station.status == 'open'
        ? colorScheme.primary
        : colorScheme.secondary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    station.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(Icons.ev_station_rounded, color: colorScheme.primary),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              station.address,
              style: TextStyle(
                color: colorScheme.secondary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.bolt, size: 18, color: colorScheme.primary),
                const SizedBox(width: 4),
                Text(
                  '${station.availablePorts} available · '
                  '${station.pricePerKwh.toStringAsFixed(2)} per kWh',
                  style: TextStyle(color: colorScheme.secondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: station.connectors
                  .map(
                    (connector) => Chip(
                      label: Text('${connector.type} ${connector.powerKw} kW'),
                    ),
                  )
                  .toList(),
            ),
            Text(
              station.status.toUpperCase(),
              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
