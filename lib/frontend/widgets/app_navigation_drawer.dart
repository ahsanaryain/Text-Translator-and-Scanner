import 'package:flutter/material.dart';

import '../app/app_routes.dart';
import 'auth_logout_dialog.dart';
import 'auth_scope.dart';
import 'drawer_brand_header.dart';
import 'drawer_destination_tile.dart';
import 'drawer_profile_header.dart';

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({required this.currentDestination, super.key});
  final AppDestination currentDestination;

  void _open(BuildContext context, AppDestination destination) {
    final navigator = Navigator.of(context);
    navigator.pop();
    goToDestination(navigator, currentDestination, destination);
  }

  Future<void> _logout(BuildContext context) async {
    if (!await AuthLogoutDialog.confirm(context) || !context.mounted) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final auth = AuthScope.of(context);
    navigator.pop();
    try {
      await auth.signOut();
      if (context.mounted) navigator.popUntil((route) => route.isFirst);
    } catch (error) {
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).currentUser;
    return Drawer(
      child: SafeArea(child: Column(children: [
        const DrawerBrandHeader(),
        if (user != null) DrawerProfileHeader(user: user),
        Expanded(child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          children: [
            _tile(context, Icons.home_rounded, 'Home', AppDestination.home),
            _tile(context, Icons.translate_rounded, 'Type & Translate',
              AppDestination.typeTranslate),
            _tile(context, Icons.history_rounded, 'History', AppDestination.history),
            _tile(context, Icons.settings_rounded, 'Settings', AppDestination.settings),
            _tile(context, Icons.info_outline_rounded, 'About App', AppDestination.about),
            const Divider(height: 24),
            DrawerDestinationTile(
              key: const ValueKey('drawer-logout-button'),
              icon: Icons.logout_rounded,
              label: 'Log Out',
              selected: false,
              onTap: () => _logout(context),
            ),
          ],
        )),
        Padding(padding: const EdgeInsets.all(16),
          child: Text('Version 1.0.0',
            style: Theme.of(context).textTheme.labelSmall)),
      ])),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label,
      AppDestination destination) => DrawerDestinationTile(
    icon: icon,
    label: label,
    selected: currentDestination == destination,
    onTap: () => _open(context, destination),
  );
}
