import 'package:flutter/material.dart';

import '../models/station.dart';

class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        station.status == 'open' ? Colors.green : Colors.blueGrey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(station.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(station.address),
            const SizedBox(height: 8),
            Text(
              '${station.availablePorts} available · '
              '${station.pricePerKwh.toStringAsFixed(2)} per kWh',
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
