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
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          pinned: false, 
          floating: true, 
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 0, // убираем стандартный toolbar
          flexibleSpace: FlexibleSpaceBar(
            background: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE3DDD2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: [
                        Icon(
                          places.isEmpty ? Icons.search_off : Icons.search,
                          size: 20,
                          color: const Color(0xFF647276),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          places.isEmpty
                              ? 'Подходящих мест пока нет'
                              : 'Найдено мест: ${places.length}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (activeLabels.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: activeLabels
                            .map(
                              (label) => Chip(
                                label: Text(
                                  label,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (controller.filters.hasActiveFilters && places.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          controller.clearFilters();
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.clear,
                              size: 16,
                              color: Color(0xFF647276),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Сбросить фильтры',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF647276),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // Список мест
        if (places.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: EmptyStateCard(
                icon: Icons.travel_explore_rounded,
                title: 'Ничего не найдено',
                description: 'Попробуйте ослабить фильтры или выбрать другую категорию.',
                actionLabel: 'Сбросить фильтры',
                onPressed: () {
                  controller.clearFilters();
                },
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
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
    );
  }
}
