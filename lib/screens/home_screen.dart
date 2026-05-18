import 'package:flutter/material.dart';
import '../models/place.dart';
import '../state/app_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = PlaceCategory.values;
    final currentFilters = controller.filters; // 🔹 один стейт

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Шапка: заголовок + кнопка выхода (только здесь)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Главная',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w900, height: 1.05),
                ),
                TextButton.icon(
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('Выйти'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF68767B),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 🔹 Градиентная карточка приветствия
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF7C6FE0),
                    Color(0xFF8B7DE0),
                    Color(0xFFA89FE8)
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x1A0B6E69),
                      blurRadius: 24,
                      offset: Offset(0, 14))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${controller.firstName}, добрый день!',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                          height: 1.08)),
                  const SizedBox(height: 10),
                  const Text('Куда хотите сходить сегодня?',
                      style: TextStyle(
                          color: Color(0xFFF5FAF8), fontSize: 17, height: 1.4)),
                  const SizedBox(height: 14),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(999)),
                    child: Text(
                        'Сохранено мест: ${controller.savedPlaces.length}',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 🔹 Категории — с правильным тоглом: нажал ещё раз = снял
            Text('Категории',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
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
                    final isSelected = currentFilters.category == category;
                    return _CategoryCard(
                      category: category,
                      count: controller.countForCategory(category),
                      isSelected: isSelected,
                      onTap: () {
                        // 🔹 Тогл: если уже выбрана — снимаем, иначе — выбираем
                        controller.toggleCategoryOnHome(category);
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            // 🔹 Быстрые фильтры
            Text('Быстрые фильтры',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilterChip(
                  label: const Text('Бесплатно'),
                  selected: currentFilters.priceLevel == PriceLevel.free,
                  onSelected: (_) => controller.toggleFreeQuickFilter(),
                ),
                FilterChip(
                  label: const Text('Рядом'),
                  selected: currentFilters.nearbyOnly,
                  onSelected: (_) => controller.toggleNearbyOnly(),
                ),
                FilterChip(
                  label: const Text('Высокий рейтинг'),
                  selected: currentFilters.highRatingOnly,
                  onSelected: (_) => controller.toggleHighRatingOnly(),
                ),
                FilterChip(
                  label: const Text('Открыто сейчас'),
                  selected: currentFilters.openNowOnly,
                  onSelected: (_) => controller.toggleOpenNowOnly(),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 🔹 Кнопка перехода к списку
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: controller.openPlacesTab,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                      'Показать места (${controller.filteredPlaces.length})',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 🔹 Карточка «Сохранённые места» (восстановлена)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE3DDD2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                        color: const Color(0xFFF2F6F5),
                        borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.bookmark_added_rounded,
                        color: Color(0xFF7C6FE0)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Сохраненные места',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          controller.savedPlaces.isEmpty
                              ? 'Пока список пуст.'
                              : 'У вас ${controller.savedPlaces.length} сохраненных мест.',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: const Color(0xFF637175)),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                      onPressed: controller.openSavedTab,
                      child: const Text('Открыть')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────────
// Вспомогательный виджет карточки категории
// ───────────────────────────────────────────────────────────────────────────────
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
          color: isSelected ? const Color(0xFF7C6FE0) : Colors.white,
          border: Border.all(
              color: isSelected
                  ? const Color(0xFF7C6FE0)
                  : const Color(0xFFE3DDD2)),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                      color: Color(0x197C6FE0),
                      blurRadius: 20,
                      offset: Offset(0, 12))
                ]
              : const <BoxShadow>[],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.15)
                    : const Color(0xFFF6F7FB),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(category.icon,
                  color: isSelected ? Colors.white : const Color(0xFF7C6FE0)),
            ),
            const Spacer(),
            Text(category.label,
                style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF1F2A2E),
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(count == 0 ? 'Нет мест' : '$count мест',
                style: TextStyle(
                    color: isSelected
                        ? const Color(0xFFE6F3F1)
                        : const Color(0xFF66767A),
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
