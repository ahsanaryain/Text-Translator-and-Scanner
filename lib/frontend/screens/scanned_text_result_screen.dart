import 'package:flutter/material.dart';
import '../../backend/scans/saved_scan_types.dart';
import '../app/app_routes.dart';
import '../view_models/scanned_text_view_model.dart';
import '../widgets/auth_scope.dart';
import '../widgets/scanned_image_preview.dart';
import '../widgets/scanned_text_actions.dart';
import '../widgets/scanned_text_editor.dart';
import 'saved_scan_form_screen.dart';

class ScannedTextResultScreen extends StatefulWidget {
  const ScannedTextResultScreen({
    required this.imagePath,
    required this.recognizedText,
    this.source = SavedScanSource.camera,
    super.key,
  });
  final String imagePath;
  final String recognizedText;
  final SavedScanSource source;

  @override
  State<ScannedTextResultScreen> createState() => _ScannedTextResultScreenState();
}

class _ScannedTextResultScreenState extends State<ScannedTextResultScreen> {
  late final TextEditingController _controller;
  late final ScannedTextViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.recognizedText.trim());
    _viewModel = ScannedTextViewModel(widget.recognizedText);
  }

  Future<void> _copy() async {
    final copied = await _viewModel.copyText();
    if (mounted) _message(copied ? 'Scanned text copied.' : 'There is no text to copy.');
  }

  Future<void> _translate() async {
    final text = _viewModel.text.trim();
    if (text.isEmpty) {
      _message('There is no text to translate.');
      return;
    }
    await Navigator.of(context).pushNamed(AppRouteNames.typeTranslate,
      arguments: <String, Object?>{
        'initialText': text,
        'source': widget.source,
      });
  }

  Future<void> _save() async {
    if (!_viewModel.hasText) {
      _message('There is no text to save.');
      return;
    }
    final user = AuthScope.of(context).currentUser;
    if (user == null) {
      _message('Please sign in again before saving scanned text.');
      return;
    }
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute<bool>(
      builder: (_) => SavedScanFormScreen(uid: user.uid,
        initialContent: _viewModel.text.trim(), initialSource: widget.source),
    ));
    if (mounted && saved == true) _message('Scanned text saved to History.');
  }

  void _message(String value) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(value), behavior: SnackBarBehavior.floating));

  @override
  void dispose() {
    _controller.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scanned Text'), actions: [
      IconButton(tooltip: 'Copy text', onPressed: _copy, icon: const Icon(Icons.copy_rounded)),
    ]),
    body: SafeArea(child: ListenableBuilder(listenable: _viewModel,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(18), children: [
        ScannedImagePreview(path: widget.imagePath),
        const SizedBox(height: 20),
        ScannedTextEditor(controller: _controller,
          onChanged: _viewModel.updateText),
        const SizedBox(height: 20),
        ScannedTextActions(
          onScanAgain: () => Navigator.of(context).pop(),
          onSave: _save,
          onTranslate: _translate,
        ),
      ]),
    )),
  );
}
