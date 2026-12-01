import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'auth_scope.dart';

class AppRouteNames {
  AppRouteNames._();

  static const String history = '/history';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String typeTranslate = '/type-translate';
}

enum AppDestination { home, history, settings, about, typeTranslate }

void _goToDestination(
  NavigatorState navigator,
  AppDestination currentDestination,
  AppDestination destination,
) {
  if (currentDestination == destination) {
    return;
  }

  switch (destination) {
    case AppDestination.home:
      navigator.popUntil((route) {
        return route.isFirst;
      });
      return;

    case AppDestination.history:
      if (currentDestination == AppDestination.home) {
        navigator.pushNamed(AppRouteNames.history);
      } else {
        navigator.pushReplacementNamed(AppRouteNames.history);
      }
      return;

    case AppDestination.settings:
      if (currentDestination == AppDestination.home) {
        navigator.pushNamed(AppRouteNames.settings);
      } else {
        navigator.pushReplacementNamed(AppRouteNames.settings);
      }
      return;

    case AppDestination.about:
      navigator.pushNamed(AppRouteNames.about);
      return;

    case AppDestination.typeTranslate:
      navigator.pushNamed(AppRouteNames.typeTranslate);
      return;
  }
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({required this.currentDestination, super.key});

  final AppDestination currentDestination;

  void _selectDestination(BuildContext context, AppDestination destination) {
    final navigator = Navigator.of(context);

    navigator.pop();

    _goToDestination(navigator, currentDestination, destination);
  }

  Future<void> _logout(BuildContext context) async {
    final authService = AuthScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Log out?'),
          content: const Text(
            'Your Firebase session will end and the Login screen will open.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || shouldLogout != true) {
      return;
    }

    navigator.pop();

    try {
      await authService.signOut();
      navigator.popUntil((route) => route.isFirst);
    } on AuthFailure catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Logout failed. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF07152F)
        : const Color(0xFFFFFFFF);

    final headerColor = isDark
        ? const Color(0xFF0A234A)
        : const Color(0xFFF4F9FF);

    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final selectedColor = isDark
        ? const Color(0xFF103B78)
        : const Color(0xFFDCEEFF);

    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    return Drawer(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: borderColor),
                    ),
                    child: Image.asset(
                      'assets/images/logo_transparent.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Text Translator',
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'and Scanner',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                children: [
                  _DrawerDestinationTile(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: 'Home',
                    isSelected: currentDestination == AppDestination.home,
                    selectedColor: selectedColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () {
                      _selectDestination(context, AppDestination.home);
                    },
                  ),
                  _DrawerDestinationTile(
                    icon: Icons.translate_outlined,
                    selectedIcon: Icons.translate_rounded,
                    label: 'Type & Translate',
                    isSelected:
                        currentDestination == AppDestination.typeTranslate,
                    selectedColor: selectedColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () {
                      _selectDestination(context, AppDestination.typeTranslate);
                    },
                  ),
                  _DrawerDestinationTile(
                    icon: Icons.history_rounded,
                    selectedIcon: Icons.history_rounded,
                    label: 'History',
                    isSelected: currentDestination == AppDestination.history,
                    selectedColor: selectedColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () {
                      _selectDestination(context, AppDestination.history);
                    },
                  ),
                  _DrawerDestinationTile(
                    icon: Icons.settings_outlined,
                    selectedIcon: Icons.settings_rounded,
                    label: 'Settings',
                    isSelected: currentDestination == AppDestination.settings,
                    selectedColor: selectedColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () {
                      _selectDestination(context, AppDestination.settings);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: borderColor),
                  ),
                  _DrawerDestinationTile(
                    icon: Icons.info_outline_rounded,
                    selectedIcon: Icons.info_rounded,
                    label: 'About App',
                    isSelected: currentDestination == AppDestination.about,
                    selectedColor: selectedColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () {
                      _selectDestination(context, AppDestination.about);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: borderColor),
                  ),
                  _DrawerDestinationTile(
                    icon: Icons.logout_rounded,
                    selectedIcon: Icons.logout_rounded,
                    label: 'Log Out',
                    isSelected: false,
                    selectedColor: selectedColor,
                    primaryText: const Color(0xFFD92D20),
                    secondaryText: const Color(0xFFD92D20),
                    onTap: () {
                      _logout(context);
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, color: secondaryText, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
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

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({required this.currentDestination, super.key});

  final AppDestination currentDestination;

  int get _selectedIndex {
    if (currentDestination == AppDestination.history) {
      return 1;
    }

    if (currentDestination == AppDestination.settings) {
      return 2;
    }

    return 0;
  }

  void _selectIndex(BuildContext context, int index) {
    final destination = switch (index) {
      1 => AppDestination.history,
      2 => AppDestination.settings,
      _ => AppDestination.home,
    };

    _goToDestination(Navigator.of(context), currentDestination, destination);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF07152F)
        : const Color(0xFFFFFFFF);

    final indicatorColor = isDark
        ? const Color(0xFF123B78)
        : const Color(0xFFDCEEFF);

    return NavigationBar(
      height: 72,
      selectedIndex: _selectedIndex,
      backgroundColor: backgroundColor,
      indicatorColor: indicatorColor,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (index) {
        _selectIndex(context, index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_rounded),
          label: 'History',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: 'Settings',
        ),
      ],
    );
  }
}

class _DrawerDestinationTile extends StatelessWidget {
  const _DrawerDestinationTile({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: isSelected ? selectedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Icon(
            isSelected ? selectedIcon : icon,
            color: isSelected ? const Color(0xFF087BFF) : secondaryText,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: primaryText,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            color: secondaryText,
            size: 14,
          ),
        ),
      ),
    );
  }
}
