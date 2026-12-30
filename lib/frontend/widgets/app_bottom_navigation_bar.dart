import 'package:flutter/material.dart';

import '../app/app_routes.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({required this.currentDestination, super.key});
  final AppDestination currentDestination;

  int get _selectedIndex => switch (currentDestination) {
    AppDestination.history => 1,
    AppDestination.settings => 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) => NavigationBar(
    height: 72,
    selectedIndex: _selectedIndex,
    onDestinationSelected: (index) => goToDestination(
      Navigator.of(context), currentDestination,
      switch (index) {
        1 => AppDestination.history,
        2 => AppDestination.settings,
        _ => AppDestination.home,
      },
    ),
    destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.history_rounded), label: 'History'),
      NavigationDestination(icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
    ],
  );
}
