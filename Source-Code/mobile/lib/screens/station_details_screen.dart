import 'package:flutter/material.dart';

import '../models/station.dart';
import '../services/favorites_service.dart';
import '../services/review_service.dart';

class StationDetailsScreen extends StatefulWidget {
  const StationDetailsScreen({super.key, required this.station});

  final Station station;

  @override
  State<StationDetailsScreen> createState() => _StationDetailsScreenState();
}

class _StationDetailsScreenState extends State<StationDetailsScreen> {
  final _authorController = TextEditingController();
  final _commentController = TextEditingController();
  late final List<StationReview> _reviews;
  int _rating = 5;
  bool _savingReview = false;
  bool _savingFavorite = false;
  bool _isFavorite = false;
  String? _favoriteError;

  Station get station => widget.station;

  @override
  void initState() {
    super.initState();
    _reviews = [...station.reviews];
    _loadFavorite();
  }

  @override
  void dispose() {
    _authorController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorite() async {
    try {
      final favorite = await FavoritesService().isFavorite(station.id);
      if (mounted) setState(() => _isFavorite = favorite);
    } catch (error) {
      if (!mounted) return;
      setState(() => _favoriteError = error.toString());
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => _savingFavorite = true);
    try {
      await FavoritesService().setFavorite(
        station.id,
        favorite: !_isFavorite,
      );
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite ? 'Added to favorites.' : 'Removed from favorites.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }

  Future<void> _submitReview() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a comment before submitting.')),
      );
      return;
    }

    setState(() => _savingReview = true);
    try {
      final review = await ReviewService().addReview(
        stationId: station.id,
        author: _authorController.text,
        rating: _rating,
        comment: comment,
      );
      if (!mounted) return;
      setState(() {
        _reviews.insert(0, review);
        _authorController.clear();
        _commentController.clear();
        _rating = 5;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review added. Thank you!')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _savingReview = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Station details'),
        actions: [
          IconButton(
            onPressed: _savingFavorite ? null : _toggleFavorite,
            tooltip: _isFavorite ? 'Remove favorite' : 'Add favorite',
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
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
              if (_favoriteError != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Could not load favorite status: $_favoriteError',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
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
          const SizedBox(height: 20),
          Text(
            'Reviews',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _ReviewForm(
            authorController: _authorController,
            commentController: _commentController,
            rating: _rating,
            saving: _savingReview,
            onRatingChanged: (rating) => setState(() => _rating = rating),
            onSubmit: _submitReview,
          ),
          const SizedBox(height: 12),
          if (_reviews.isEmpty)
            const _DetailsCard(children: [Text('No reviews yet. Be the first!')])
          else
            ..._reviews.map((review) => _ReviewCard(review: review)),
        ],
      ),
    );
  }

  class _ReviewForm extends StatelessWidget {
    const _ReviewForm({
      required this.authorController,
      required this.commentController,
      required this.rating,
      required this.saving,
      required this.onRatingChanged,
      required this.onSubmit,
    });

    final TextEditingController authorController;
    final TextEditingController commentController;
    final int rating;
    final bool saving;
    final ValueChanged<int> onRatingChanged;
    final VoidCallback onSubmit;

    @override
    Widget build(BuildContext context) {
      return _DetailsCard(
        children: [
          TextField(
            controller: authorController,
            maxLength: 80,
            decoration: const InputDecoration(
              labelText: 'Name (optional)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: rating,
            decoration: const InputDecoration(labelText: 'Rating'),
            items: List.generate(
              5,
              (index) => DropdownMenuItem(
                value: index + 1,
                child: Text('${index + 1} star${index == 0 ? '' : 's'}'),
              ),
            ),
            onChanged: saving ? null : (value) {
              if (value != null) onRatingChanged(value);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: commentController,
            maxLength: 1000,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Your review',
              hintText: 'Share useful details about this charging station',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: saving ? null : onSubmit,
            child: Text(saving ? 'Submitting…' : 'Submit review'),
          ),
        ],
      );
    }
  }

  class _ReviewCard extends StatelessWidget {
    const _ReviewCard({required this.review});

    final StationReview review;

    @override
    Widget build(BuildContext context) {
      return _DetailsCard(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.author,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text('${'★' * review.rating}${'☆' * (5 - review.rating)}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment),
        ],
      );
    }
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
