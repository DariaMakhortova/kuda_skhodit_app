import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/place_card.dart';

class PlacesScreen extends StatelessWidget {
  const PlacesScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final places = controller.filteredPlaces;
    final activeLabels = controller.activeFilterLabels;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE3DDD2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  places.isEmpty
                      ? 'Подходящих мест пока нет'
                      : 'Найдено мест: ${places.length}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Изменяйте категорию и фильтры, чтобы быстро собрать подходящую подборку.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF647276),
                    height: 1.4,
                  ),
                ),
                if (activeLabels.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activeLabels
                        .map(
                          (label) => Chip(
                            label: Text(label),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (controller.filters.hasActiveFilters) ...<Widget>[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      controller.clearFilters();
                    },
                    child: const Text('Сбросить все фильтры'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: places.isEmpty
                ? Center(
                    child: EmptyStateCard(
                      icon: Icons.travel_explore_rounded,
                      title: 'Ничего не найдено',
                      description:
                          'Попробуйте ослабить фильтры или выбрать другую категорию.',
                      actionLabel: 'Сбросить фильтры',
                      onPressed: () {
                        controller.clearFilters();
                      },
                    ),
                  )
                : ListView.separated(
                    itemCount: places.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final place = places[index];
                      return PlaceCard(
                        place: place,
                        isSaved: controller.isSaved(place.id),
                        onToggleSaved: () {
                          controller.toggleSaved(place.id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
