import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app_routes.dart';
import '../view_models/settings_view_model.dart';
import '../widgets/app_bottom_navigation_bar.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/help_support_dialog.dart';
import 'settings_actions_section.dart';
import 'settings_history_section.dart';
import 'settings_language_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _viewModel = SettingsViewModel();

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.loadPreferences());
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text), behavior: SnackBarBehavior.floating,
    ));

  Future<void> _clearCache() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Clear temporary cache?'),
        content: const Text(
          'This removes temporary files only. Your History entries will not be deleted.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Clear cache')),
        ],
      ),
    );
    if (!mounted || shouldClear != true) return;
    final message = await _viewModel.clearTemporaryCache();
    if (mounted) _message(message);
  }

  void _openHelp() => unawaited(showDialog<void>(
    context: context,
    builder: (_) => const HelpSupportDialog(),
  ));

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => Scaffold(
      drawer: const AppNavigationDrawer(
        currentDestination: AppDestination.settings,
      ),
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        SettingsLanguageSection(viewModel: _viewModel),
        const SizedBox(height: 24),
        const SettingsHistorySection(),
        const SizedBox(height: 24),
        SettingsActionsSection(
          onClearCache: _clearCache,
          onAbout: () => Navigator.of(context).pushNamed(AppRouteNames.about),
          onHelp: _openHelp,
        ),
      ]),
      bottomNavigationBar: const AppBottomNavigationBar(
        currentDestination: AppDestination.settings,
      ),
    ),
  );
}
