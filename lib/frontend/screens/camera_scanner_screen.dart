import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../backend/scans/saved_scan_types.dart';
import '../../backend/scanner/scanned_image.dart';
import '../view_models/camera_scanner_view_model.dart';
import '../widgets/camera_controls.dart';
import '../widgets/camera_preview_surface.dart';
import '../widgets/camera_status_panel.dart';
import '../widgets/scan_guide_overlay.dart';
import 'scanned_text_result_screen.dart';

class CameraScannerScreen extends StatefulWidget {
  const CameraScannerScreen({super.key});
  @override
  State<CameraScannerScreen> createState() => _CameraScannerScreenState();
}

class _CameraScannerScreenState extends State<CameraScannerScreen>
    with WidgetsBindingObserver {
  final _viewModel = CameraScannerViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_viewModel.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(_viewModel.handleLifecycle(state));
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message),
      behavior: SnackBarBehavior.floating));

  Future<void> _toggleFlash() async {
    await _viewModel.toggleFlash();
    if (mounted && _viewModel.errorMessage != null) {
      _showMessage(_viewModel.errorMessage!);
    }
  }

  Future<void> _chooseFromGallery() async {
    final image = await _viewModel.scanGallery();
    if (!mounted) return;
    if (image == null) {
      final message = _viewModel.errorMessage;
      if (message != null) _showMessage(message);
      return;
    }
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => ScannedTextResultScreen(
        imagePath: image.path,
        recognizedText: image.text,
        source: SavedScanSource.gallery,
      ),
    ));
  }

  Future<void> _capture() async {
    final ScannedImage? image = await _viewModel.capture();
    if (!mounted) return;
    if (image == null) {
      final message = _viewModel.errorMessage;
      if (message != null) _showMessage(message);
      return;
    }
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => ScannedTextResultScreen(imagePath: image.path,
        recognizedText: image.text, source: SavedScanSource.camera),
    ));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF020617)),
    child: Scaffold(backgroundColor: const Color(0xFF020617),
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white,
        title: const Text('Scan Text'),
        leading: IconButton(tooltip: 'Close', icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop()),
        actions: [IconButton(tooltip: 'Choose from gallery',
          onPressed: _chooseFromGallery,
          icon: const Icon(Icons.photo_library_outlined))]),
      body: ListenableBuilder(listenable: _viewModel, builder: (context, _) => Column(
        children: [
          Expanded(child: Stack(fit: StackFit.expand, children: [
            if (_viewModel.isReady && _viewModel.controller != null)
              CameraPreviewSurface(controller: _viewModel.controller!)
            else
              CameraStatusPanel(message: _viewModel.errorMessage, onRetry: _viewModel.initialize),
            if (_viewModel.isReady) const ScanGuideOverlay(),
          ])),
          if (_viewModel.isReady) CameraControls(
            flashOn: _viewModel.isFlashOn,
            isCapturing: _viewModel.isCapturing,
            canSwitch: _viewModel.canSwitchCamera,
            onFlash: _toggleFlash,
            onCapture: _capture,
            onSwitch: _viewModel.switchCamera,
          ),
        ],
      )),
    ),
  );
}
