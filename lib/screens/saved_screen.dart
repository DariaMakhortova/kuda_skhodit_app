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

    return CustomScrollView(
      slivers: <Widget>[
        // Плавающая плашка (исчезает при прокрутке)
        SliverAppBar(
          pinned: false,
          floating: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 0,
          flexibleSpace: FlexibleSpaceBar(
            background: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                child: Row(
                  children: [
                    Icon(
                      savedPlaces.isEmpty
                          ? Icons.bookmark_outline_rounded
                          : Icons.bookmark_rounded,
                      size: 20,
                      color: savedPlaces.isEmpty
                          ? const Color(0xFF7C6FE0)
                          : Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      savedPlaces.isEmpty
                          ? 'Пока нет сохраненных мест'
                          : 'Сохранено мест: ${savedPlaces.length}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Список сохраненных мест
        if (savedPlaces.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: EmptyStateCard(
                icon: Icons.bookmark_outline_rounded,
                title: 'Список пока пуст',
                description:
                    'Добавьте понравившиеся места из общего списка, чтобы вернуться к ним позже.',
                actionLabel: 'Открыть список мест',
                onPressed: controller.openPlacesTab,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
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
    );
  }
}
