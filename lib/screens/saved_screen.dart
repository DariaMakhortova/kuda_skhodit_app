import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/place_card.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final savedPlaces = controller.savedPlaces;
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
            child: Text(
              savedPlaces.isEmpty
                  ? 'Пока нет сохраненных мест.'
                  : 'Сохранено мест: ${savedPlaces.length}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: savedPlaces.isEmpty
                ? Center(
                    child: EmptyStateCard(
                      icon: Icons.bookmark_outline_rounded,
                      title: 'Список пока пуст',
                      description:
                          'Добавьте понравившиеся места из общего списка, чтобы вернуться к ним позже.',
                      actionLabel: 'Открыть список мест',
                      onPressed: controller.openPlacesTab,
                    ),
                  )
                : ListView.separated(
                    itemCount: savedPlaces.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final place = savedPlaces[index];
                      return PlaceCard(
                        place: place,
                        isSaved: true,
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
