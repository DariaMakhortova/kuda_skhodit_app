import 'package:flutter/material.dart';

import '../models/place.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.isSaved,
    required this.onToggleSaved,
  });

  final Place place;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final openColor = place.isOpen ? const Color.fromARGB(255, 18, 11, 110) : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE3DDD2)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F253238),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      place.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Color(0xFFE07A2F),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${place.rating.toStringAsFixed(1)} · ${place.category.label}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color.fromARGB(255, 98, 102, 116),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isSaved
                    ? 'Убрать из сохраненных'
                    : 'Сохранить место',
                onPressed: onToggleSaved,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved
                      ? const Color(0xFFE07A2F)
                      : const Color.fromARGB(255, 98, 102, 116),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _MetaChip(
                icon: Icons.location_city_rounded,
                label: place.district,
              ),
              _MetaChip(
                icon: Icons.sell_rounded,
                label: place.priceLabel,
              ),
              _MetaChip(
                icon: place.format == VisitFormat.active
                    ? Icons.directions_run_rounded
                    : place.format == VisitFormat.food
                        ? Icons.restaurant_rounded
                        : place.format == VisitFormat.cinema
                            ? Icons.local_movies_rounded
                            : Icons.park_rounded,
                label: place.format.label,
              ),
              _MetaChip(
                icon: place.isOpen
                    ? Icons.schedule_rounded
                    : Icons.lock_clock_rounded,
                label: place.isOpen ? 'Открыто' : 'Закрыто',
                foregroundColor: openColor,
              ),
              if (place.isNearby)
                const _MetaChip(
                  icon: Icons.near_me_rounded,
                  label: 'Рядом',
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            place.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color.fromARGB(255, 98, 102, 116),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const Icon(
                Icons.place_rounded,
                size: 18,
                color: Color(0xFF0B6E69),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  place.address,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.foregroundColor = const Color.fromARGB(255, 85, 87, 105),
  });

  final IconData icon;
  final String label;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F3),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
