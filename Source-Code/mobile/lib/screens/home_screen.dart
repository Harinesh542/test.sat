import 'package:flutter/material.dart';

import '../models/station.dart';
import '../services/station_service.dart';
import '../widgets/station_card.dart';
import 'favorites_screen.dart';
import 'map_screen.dart';
import 'search_screen.dart';
import 'station_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.loadStations});

  final Future<List<Station>> Function()? loadStations;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Station>> _stations;

  @override
  void initState() {
    super.initState();
    _stations = _loadStations();
  }

  void _refresh() {
    setState(() {
      _stations = _loadStations();
    });
  }

  Future<List<Station>> _loadStations() =>
      widget.loadStations?.call() ?? StationService().fetchStations();

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF102A43);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Electric Track',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh stations',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Station>>(
        future: _stations,
        builder: (context, snapshot) {
          final stations = snapshot.data ?? const <Station>[];
          final filteredStations = stations;
          final popularStations = [...filteredStations]
            ..sort((a, b) => b.availablePorts.compareTo(a.availablePorts));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to Electric Track',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Find a charging station for your next trip.',
                      style: TextStyle(color: Color(0xFFD7E4EF)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                readOnly: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
                ),
                decoration: const InputDecoration(
                  hintText: 'Search stations, cities, or locations',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 24),
              _SectionHeading(
                title: 'Nearby charging stations',
                subtitle: 'Stations available on your network',
                action: 'View all',
                onAction: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StationListScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                _LoadError(onRetry: _refresh)
              else if (filteredStations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No matching charging stations found.'),
                )
              else
                ...filteredStations
                    .take(3)
                    .map((station) => StationCard(station: station)),
              const SizedBox(height: 12),
              const _SectionHeading(
                title: 'Popular stations',
                subtitle: 'Featured by available charger count',
              ),
              const SizedBox(height: 8),
              if (!snapshot.hasError && popularStations.isNotEmpty)
                ...popularStations
                    .take(3)
                    .map((station) => StationCard(station: station))
              else if (!snapshot.hasError &&
                  snapshot.connectionState != ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Popular stations will appear here.'),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
        ],
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MapScreen()),
            );
          } else if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FavoritesScreen()),
            );
          }
        },
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Text('Could not load charging stations.'),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
