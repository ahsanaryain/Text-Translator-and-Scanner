import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan_types.dart';
import '../app/app_routes.dart';
import '../view_models/home_view_model.dart';
import '../widgets/app_bottom_navigation_bar.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/home_action_card.dart';
import 'camera_scanner_screen.dart';
import 'scanned_text_result_screen.dart';
import 'scan_options_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel = HomeViewModel();

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  Future<void> _openScanner() async {
    final source = await showScanOptionsSheet(context);
    if (!mounted || source == null) return;
    if (source == ScanSource.camera) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const CameraScannerScreen()),
      );
      return;
    }
    final image = await _viewModel.scanGallery();
    if (!mounted) return;
    if (image == null) {
      if (_viewModel.errorMessage != null) _message(_viewModel.errorMessage!);
      return;
    }
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => ScannedTextResultScreen(imagePath: image.path,
        recognizedText: image.text, source: SavedScanSource.gallery),
    ));
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(currentDestination: AppDestination.home),
      appBar: AppBar(
        leading: Builder(builder: (context) => IconButton(
          key: const ValueKey('open-navigation-drawer'),
          tooltip: 'Open navigation menu',
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu_rounded),
        )),
        title: const Text('Home'),
      ),
      body: SafeArea(child: ListenableBuilder(listenable: _viewModel,
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 20),
              Text('Scan • Translate • Understand', textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Break language barriers with a tap.', textAlign: TextAlign.center),
              const SizedBox(height: 22),
              Text('Choose an action', style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, constraints) {
                final scan = HomeActionCard(title: 'Scan Text',
                  description: 'Capture printed text from a photo.',
                  icon: Icons.document_scanner_rounded, color: const Color(0xFF087BFF),
                  onTap: _openScanner);
                final translate = HomeActionCard(title: 'Type & Translate',
                  description: 'Enter text and choose languages.',
                  icon: Icons.translate_rounded, color: const Color(0xFF00AFA5),
                  onTap: () => Navigator.of(context).pushNamed(AppRouteNames.typeTranslate));
                return constraints.maxWidth < 480
                    ? Column(children: [scan, translate])
                    : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Expanded(child: scan), Expanded(child: translate)]);
              }),
              if (_viewModel.isProcessingGallery) const LinearProgressIndicator(),
            ]),
          )),
      )),
      ),
      bottomNavigationBar: const AppBottomNavigationBar(currentDestination: AppDestination.home),
    );
  }
}
