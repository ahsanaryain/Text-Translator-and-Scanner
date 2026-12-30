import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_repository.dart';
import '../../backend/scans/saved_scan_types.dart';
import '../view_models/saved_scan_form_view_model.dart';
import '../widgets/saved_scan_metadata_fields.dart';
import '../widgets/saved_scan_submit_button.dart';
import '../widgets/saved_scan_text_fields.dart';

class SavedScanFormScreen extends StatefulWidget {
  const SavedScanFormScreen({
    required this.uid,
    this.record,
    this.initialContent,
    this.initialSource = SavedScanSource.typed,
    super.key,
  });
  final String uid;
  final SavedScan? record;
  final String? initialContent;
  final SavedScanSource initialSource;

  @override
  State<SavedScanFormScreen> createState() => _SavedScanFormScreenState();
}

class _SavedScanFormScreenState extends State<SavedScanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late final TextEditingController _priority;
  late final SavedScanFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.record?.title ?? '');
    _content = TextEditingController(
      text: widget.record?.content ?? widget.initialContent ?? '',
    );
    _priority = TextEditingController(text: widget.record?.priority.toString() ?? '3');
    _viewModel = SavedScanFormViewModel(
      uid: widget.uid, repository: SavedScanRepository(), record: widget.record,
      initialSource: widget.initialSource,
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await _viewModel.save(title: _title.text, content: _content.text,
        priority: int.parse(_priority.text.trim()));
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _message(error.toString());
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _priority.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_viewModel.isEditing ? 'Edit saved scan' : 'Add saved scan')),
    body: ListenableBuilder(listenable: _viewModel, builder: (context, _) => Form(
      key: _formKey,
      child: ListView(padding: const EdgeInsets.all(18), children: [
        Text(_viewModel.isEditing
          ? 'Update this record. Its creation time stays unchanged.'
          : 'Save recognized text to your private History.'),
        const SizedBox(height: 18),
        SavedScanTextFields(title: _title, content: _content,
          enabled: !_viewModel.isSaving, record: widget.record),
        const SizedBox(height: 12),
        TextFormField(controller: _priority, enabled: !_viewModel.isSaving,
          keyboardType: TextInputType.number,
          validator: (value) => _priorityValidator(value),
          decoration: const InputDecoration(labelText: 'Priority (1–5)',
            border: OutlineInputBorder())),
        const SizedBox(height: 12),
        SavedScanMetadataFields(viewModel: _viewModel),
        const SizedBox(height: 20),
        SavedScanSubmitButton(isSaving: _viewModel.isSaving,
          isEditing: _viewModel.isEditing, onPressed: _save),
      ]),
    )),
  );

  String? _priorityValidator(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    return number == null || number < 1 || number > 5
        ? 'Priority must be between 1 and 5.' : null;
  }
}
