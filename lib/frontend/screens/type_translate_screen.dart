import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_types.dart';
import '../app/type_translate_arguments.dart';
import '../view_models/type_translate_view_model.dart';
import '../widgets/auth_scope.dart';
import '../widgets/language_picker_row.dart';
import '../widgets/translate_input_card.dart';
import '../widgets/translate_output_card.dart';

class TypeTranslateScreen extends StatefulWidget {
  const TypeTranslateScreen({
    this.initialText,
    this.historyRecord,
    this.initialSource = SavedScanSource.typed,
    super.key,
  });

  final String? initialText;
  final SavedScan? historyRecord;
  final SavedScanSource initialSource;

  static TypeTranslateScreen fromArguments(Object? value) {
    final arguments = TypeTranslateArguments.parse(value);
    return TypeTranslateScreen(
      initialText: arguments.initialText,
      historyRecord: arguments.record,
      initialSource: arguments.source,
    );
  }

  @override
  State<TypeTranslateScreen> createState() => _TypeTranslateScreenState();
}

class _TypeTranslateScreenState extends State<TypeTranslateScreen> {
  late final TextEditingController _input;
  late final TypeTranslateViewModel _viewModel;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _input = TextEditingController(
      text: widget.initialText ?? widget.historyRecord?.content ?? '',
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _viewModel = TypeTranslateViewModel(
      authService: AuthScope.of(context),
      historyRecord: widget.historyRecord,
      initialSource: widget.initialSource,
    );
    _initialized = true;
    unawaited(_viewModel.loadPreferences());
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  Future<void> _translate() async {
    FocusScope.of(context).unfocus();
    await _viewModel.translate(_input.text);
    if (!mounted) return;
    final message = _viewModel.errorMessage ?? _viewModel.feedbackMessage;
    if (message != null) _message(message);
  }

  Future<void> _copy() async {
    if (_viewModel.translation.trim().isEmpty) {
      _message('There is no translated text to copy.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: _viewModel.translation.trim()));
    if (mounted) _message('Translation copied.');
  }

  void _clear() {
    _input.clear();
    _viewModel.clearTranslation();
  }

  @override
  void dispose() {
    _input.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Type & Translate'), centerTitle: true),
    body: ListenableBuilder(listenable: _viewModel, builder: (context, _) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(padding: const EdgeInsets.all(18), children: [
        Text('Choose languages', style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        LanguagePickerRow(viewModel: _viewModel),
        const SizedBox(height: 16),
        TranslateInputCard(controller: _input, onClear: _clear),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _viewModel.isTranslating || _viewModel.isSavingHistory ||
              _viewModel.isLoadingPreferences ? null : _translate,
          icon: _viewModel.isTranslating || _viewModel.isSavingHistory
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.translate_rounded),
          label: Text(_viewModel.isTranslating ? 'Translating...' :
            _viewModel.isSavingHistory ? 'Saving to History...' : 'Translate'),
        ),
        const SizedBox(height: 16),
        TranslateOutputCard(translation: _viewModel.translation,
          language: _viewModel.targetLanguage,
          rightToLeft: _viewModel.usesRightToLeftText, onCopy: _copy),
        if (_viewModel.feedbackMessage != null) ...[
          const SizedBox(height: 8),
          Text(_viewModel.feedbackMessage!, textAlign: TextAlign.center),
        ],
        if (_viewModel.isSavingHistory) ...[
          const SizedBox(height: 6),
          const LinearProgressIndicator(),
        ],
        if (_viewModel.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(_viewModel.errorMessage!, textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: 10),
        const Text(
          'Translation runs on your device. First use may take longer while the language model downloads; later translations are usually faster.',
          textAlign: TextAlign.center,
        ),
      ]),
    )),
  );
}
