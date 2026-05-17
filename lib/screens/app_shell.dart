import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import 'filters_screen.dart';
import 'home_screen.dart';
import 'places_screen.dart';
import 'saved_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _openFilters(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FiltersScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final titles = <String>[
          'Куда сходить?',
          'Список мест',
          'Сохраненные места',
        ];

        final screens = <Widget>[
          HomeScreen(controller: controller),
          PlacesScreen(controller: controller),
          SavedScreen(controller: controller),
        ];

        return Scaffold(
          appBar: controller.selectedTabIndex == 0
              ? null
              : AppBar(
                  title: Text(titles[controller.selectedTabIndex]),
                  actions: <Widget>[
                    if (controller.selectedTabIndex == 1)
                      IconButton(
                        tooltip: 'Фильтры',
                        onPressed: () => _openFilters(context),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    IconButton(
                      tooltip: 'Выйти',
                      onPressed: () {
                        controller.logout();
                      },
                      icon: const Icon(Icons.logout_rounded),
                    ),
                  ],
                ),
          body: IndexedStack(
            index: controller.selectedTabIndex,
            children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.selectedTabIndex,
            onDestinationSelected: (index) {
              controller.setSelectedTab(index);
            },
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Главная',
              ),
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Места',
              ),
              NavigationDestination(
                icon: _SavedIcon(count: controller.savedPlaces.length),
                selectedIcon: _SavedIcon(
                  count: controller.savedPlaces.length,
                  selected: true,
                ),
                label: 'Сохраненные',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedIcon extends StatelessWidget {
  const _SavedIcon({
    required this.count,
    this.selected = false,
  });

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(
          selected ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        ),
        if (count > 0)
          Positioned(
            top: -5,
            right: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
