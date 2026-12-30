import 'package:material_ui/material_ui.dart';

import '../models/station.dart';
import '../screens/station_details_screen.dart';

class StationCard extends StatelessWidget {
  const StationCard({
    super.key,
    required this.station,
    this.isFavorite,
    this.onToggleFavorite,
  });

  final Station station;
  final bool? isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isOpen = station.status == 'open';
    final connectorTypes = station.connectors
        .map((connector) => '${connector.type} (${connector.powerKw} kW)')
        .join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StationDetailsScreen(station: station),
          ),
        ),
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        station.status.toUpperCase(),
                        style: TextStyle(
                          color: isOpen
                              ? colorScheme.primary
                              : colorScheme.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isFavorite != null && onToggleFavorite != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Remove favorite',
                          onPressed: onToggleFavorite,
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _StationDetail(
                icon: Icons.location_on_outlined,
                text: station.address,
              ),
              const SizedBox(height: 10),
              _StationDetail(
                icon: Icons.ev_station_outlined,
                text: connectorTypes,
              ),
              const SizedBox(height: 8),
              _StationDetail(
                icon: Icons.payments_outlined,
                text: '${station.pricePerKwh.toStringAsFixed(2)} per kWh',
              ),
              const SizedBox(height: 8),
              _StationDetail(
                icon: Icons.access_time,
                text: station.openingHours,
              ),
              const SizedBox(height: 8),
              Text(
                '${station.availablePorts} charging ports available',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationDetail extends StatelessWidget {
  const _StationDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
