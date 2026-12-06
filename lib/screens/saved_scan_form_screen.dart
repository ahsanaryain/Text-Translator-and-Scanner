import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/saved_scan.dart';
import '../services/saved_scan_repository.dart';
import '../utils/saved_scan_validators.dart';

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
  final _repository = SavedScanRepository();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _priorityController;

  late SavedScanCategory _category;
  late SavedScanSource _source;
  late SavedScanStatus _status;
  late bool _isFavorite;
  bool _isSaving = false;

  bool get _isEditing => widget.record != null;

  @override
  void initState() {
    super.initState();
    final record = widget.record;

    _titleController = TextEditingController(text: record?.title ?? '');
    _contentController = TextEditingController(
      text: record?.content ?? widget.initialContent ?? '',
    );
    _priorityController = TextEditingController(
      text: record?.priority.toString() ?? '3',
    );
    _category = record?.category ?? SavedScanCategory.study;
    _source = record?.source ?? widget.initialSource;
    _status = record?.status ?? SavedScanStatus.active;
    _isFavorite = record?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final record = SavedScan(
      id: widget.record?.id ?? '',
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      category: _category,
      priority: int.parse(_priorityController.text.trim()),
      isFavorite: _isFavorite,
      status: _status,
      source: _source,
      createdAt: widget.record?.createdAt,
      updatedAt: widget.record?.updatedAt,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      if (_isEditing) {
        await _repository.update(widget.uid, record);
      } else {
        await _repository.create(widget.uid, record);
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on SavedScanFailure catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      _showMessage('The saved scan could not be saved. Please try again.');
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  InputDecoration _decoration(
    String label, {
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      alignLabelWithHint: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit saved scan' : 'Add saved scan'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            children: [
              Text(
                _isEditing
                    ? 'Update the saved OCR record. Its creation time will stay unchanged.'
                    : 'Save recognized text to your private History.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant, height: 1.45),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('saved-scan-title'),
                controller: _titleController,
                enabled: !_isSaving,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 50,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                validator: SavedScanValidators.title,
                decoration: _decoration(
                  'Title',
                  hint: 'For example: Biology lecture notes',
                  icon: Icons.title_rounded,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('saved-scan-content'),
                controller: _contentController,
                enabled: !_isSaving,
                minLines: 7,
                maxLines: 10,
                maxLength: 5000,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                validator: SavedScanValidators.content,
                decoration: _decoration(
                  'Scanned text',
                  hint: 'Review and correct the OCR text before saving.',
                  icon: Icons.notes_rounded,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SavedScanCategory>(
                key: const ValueKey('saved-scan-category'),
                initialValue: _category,
                decoration: _decoration(
                  'Category',
                  hint: 'Choose a category',
                  icon: Icons.category_outlined,
                ),
                items: SavedScanCategory.values
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
                validator: (value) =>
                    value == null ? 'Choose a category.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('saved-scan-priority'),
                controller: _priorityController,
                enabled: !_isSaving,
                keyboardType: TextInputType.number,
                validator: SavedScanValidators.priority,
                decoration: _decoration(
                  'Priority (1–5)',
                  hint: '3',
                  icon: Icons.low_priority_rounded,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<SavedScanSource>(
                key: const ValueKey('saved-scan-source'),
                initialValue: _source,
                decoration: _decoration(
                  'Text source',
                  hint: 'Choose the source',
                  icon: Icons.input_rounded,
                ),
                items: SavedScanSource.values
                    .map(
                      (source) => DropdownMenuItem(
                        value: source,
                        child: Text(source.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _source = value);
                        }
                      },
                validator: (value) =>
                    value == null ? 'Choose a text source.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<SavedScanStatus>(
                key: const ValueKey('saved-scan-status'),
                initialValue: _status,
                decoration: _decoration(
                  'Status',
                  hint: 'Choose the status',
                  icon: Icons.flag_outlined,
                ),
                items: SavedScanStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                validator: (value) => value == null ? 'Choose a status.' : null,
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: SwitchListTile.adaptive(
                  key: const ValueKey('saved-scan-favorite'),
                  title: const Text('Mark as favorite'),
                  subtitle: const Text('You can still change this later.'),
                  value: _isFavorite,
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _isFavorite = value),
                  secondary: const Icon(Icons.star_border_rounded),
                ),
              ),
              const SizedBox(height: 26),
              FilledButton.icon(
                key: const ValueKey('saved-scan-submit'),
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _isEditing
                            ? Icons.save_rounded
                            : Icons.bookmark_add_rounded,
                      ),
                label: Text(
                  _isSaving
                      ? 'Saving…'
                      : _isEditing
                      ? 'Save changes'
                      : 'Save scan',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
