import 'package:material_ui/material_ui.dart';

import '../models/station.dart';
import '../services/station_service.dart';
import '../widgets/station_card.dart';

class StationListScreen extends StatefulWidget {
  const StationListScreen({super.key});

  @override
  State<StationListScreen> createState() => _StationListScreenState();
}

class _StationListScreenState extends State<StationListScreen> {
  final _searchController = TextEditingController();
  late Future<List<Station>> _stations;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _stations = StationService().fetchStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _stations = StationService().fetchStations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Electric Track',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh stations',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Search stations by name or area',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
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
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _refresh,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                final stations = (snapshot.data ?? []).where((station) {
                  final query = _search.toLowerCase();
                  return station.name.toLowerCase().contains(query) ||
                      station.address.toLowerCase().contains(query);
                }).toList();

                if (stations.isEmpty) {
                  return const Center(child: Text('No stations found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: stations.length,
                  itemBuilder: (context, index) =>
                      StationCard(station: stations[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
