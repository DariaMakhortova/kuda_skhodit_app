import 'package:flutter/material.dart';

import '../models/place.dart';
import '../state/app_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = PlaceCategory.values;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _HomeHeader(controller: controller),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Color(0xFF7C6FE0),
                    Color(0xFF8B7DE0), 
                    Color(0xFFA89FE8),
                  ],
                ),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x1A0B6E69),
                    blurRadius: 24,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${controller.firstName}, добрый день!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Куда хотите сходить сегодня?',
                    style: TextStyle(
                      color: Color(0xFFF5FAF8),
                      fontSize: 17,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Сохранено мест: ${controller.savedPlaces.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6EB),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFF4C996)),
              ),
              child: Text(
                'Выберите категорию и быстрые фильтры, а затем откройте список мест.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF9A5718),
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Категории',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 760 ? 3 : 2;
                return GridView.builder(
                  itemCount: categories.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryCard(
                      category: category,
                      count: controller.countForCategory(category),
                      isSelected: controller.filters.category == category,
                      onTap: () {
                        controller.openPlacesWithCategory(category);
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Быстрые фильтры',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                FilterChip(
                  label: const Text('Бесплатно'),
                  selected: controller.filters.priceLevel == PriceLevel.free,
                  onSelected: (_) {
                    controller.toggleFreeQuickFilter();
                  },
                ),
                FilterChip(
                  label: const Text('Рядом'),
                  selected: controller.filters.nearbyOnly,
                  onSelected: (_) {
                    controller.toggleNearbyOnly();
                  },
                ),
                FilterChip(
                  label: const Text('Высокий рейтинг'),
                  selected: controller.filters.highRatingOnly,
                  onSelected: (_) {
                    controller.toggleHighRatingOnly();
                  },
                ),
                FilterChip(
                  label: const Text('Открыто сейчас'),
                  selected: controller.filters.openNowOnly,
                  onSelected: (_) {
                    controller.toggleOpenNowOnly();
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: controller.openPlacesTab,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Показать места (${controller.filteredPlaces.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color.fromARGB(255, 248, 239, 239)),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F6F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.bookmark_added_rounded,
                      color:   Color(0xFF7C6FE0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Сохраненные места',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.savedPlaces.isEmpty
                              ? 'Пока список пуст.'
                              : 'У вас ${controller.savedPlaces.length} сохраненных мест.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF637175),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: controller.openSavedTab,
                    child: const Text('Открыть'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.controller,
  });

  final AppController controller;

  Future<void> _confirmDeleteProfile(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить профиль?'),
          content: const Text(
            'Данные пользователя, фильтры и сохраненные места будут удалены.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await controller.deleteProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Главная',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Выберите категорию и соберите подборку мест.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF68767B),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 110,
          child: Column(
            children: <Widget>[
              _HeaderActionButton(
                label: 'Выйти',
                backgroundColor: const Color(0xFFEFF5F4),
                foregroundColor: const Color(0xFF7C6FE0),
                onPressed: () {
                  controller.logout();
                },
              ),
              const SizedBox(height: 8),
              _HeaderActionButton(
                label: 'Удалить',
                backgroundColor: const Color(0xFFFEEBEC),
                foregroundColor: const Color(0xFFC0394B),
                onPressed: () => _confirmDeleteProfile(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final PlaceCategory category;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isSelected ?   Color(0xFF7C6FE0) : Colors.white,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF7C6FE0)
                : const Color(0xFFE3DDD2),
          ),
          boxShadow: isSelected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x197C6FE0), 
                    blurRadius: 20,
                    offset: Offset(0, 12),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.15)
                    : const Color(0xFFF6F7FB),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                category.icon,
                color: isSelected ? Colors.white : const Color(0xFF7C6FE0),
              ),
            ),
            const Spacer(),
            Text(
              category.label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF1F2A2E),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              count == 0 ? 'Нет мест' : '$count мест',
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFFE6F3F1)
                    : const Color(0xFF66767A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
