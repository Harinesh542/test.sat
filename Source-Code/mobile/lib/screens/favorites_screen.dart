import 'package:flutter/material.dart';

import '../models/station.dart';
import '../services/favorites_service.dart';
import '../widgets/station_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Station>> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = FavoritesService().fetchFavorites();
  }

  void _refresh() {
    setState(() => _favorites = FavoritesService().fetchFavorites());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite stations'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh favorites',
          ),
        ],
      ),
      body: FutureBuilder<List<Station>>(
        future: _favorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snapshot.error.toString()),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }
          final stations = snapshot.data ?? const <Station>[];
          if (stations.isEmpty) {
            return const Center(
              child: Text('You have no favorite stations yet.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: stations.length,
            itemBuilder: (context, index) => StationCard(
              station: stations[index],
              isFavorite: true,
              onToggleFavorite: () {
                FavoritesService()
                    .setFavorite(stations[index].id, favorite: false)
                    .then((_) {
                      if (mounted) _refresh();
                    })
                    .catchError((Object error) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error.toString().replaceFirst('Exception: ', ''),
                          ),
                        ),
                      );
                    });
              },
            ),
          );
        },
      ),
    );
  }
}
