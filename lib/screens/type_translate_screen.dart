import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/translation_service.dart';

class TypeTranslateScreen extends StatefulWidget {
  const TypeTranslateScreen({super.key, this.initialText});

  final String? initialText;

  @override
  State<TypeTranslateScreen> createState() => _TypeTranslateScreenState();
}

class _TypeTranslateScreenState extends State<TypeTranslateScreen> {
  static const List<String> _languages = [
    'English',
    'Urdu',
    'Arabic',
    'Hindi',
    'Spanish',
    'French',
    'German',
  ];

  late final TextEditingController _inputController;
  final TextEditingController _translationController = TextEditingController();
  final TranslationService _translationService = TranslationService();

  String _sourceLanguage = 'English';
  String _targetLanguage = 'Urdu';
  bool _isTranslating = false;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: widget.initialText ?? '');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _swapLanguages() {
    if (_isTranslating) return;

    FocusScope.of(context).unfocus();

    setState(() {
      final previousSource = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = previousSource;
    });

    final translatedText = _translationController.text.trim();

    if (translatedText.isNotEmpty) {
      final inputText = _inputController.text;

      _inputController
        ..text = translatedText
        ..selection = TextSelection.collapsed(offset: translatedText.length);

      _translationController.text = inputText;
    }
  }

  void _clearInput() {
    if (_isTranslating) return;

    _inputController.clear();
    _translationController.clear();
  }

  Future<void> _translateText() async {
    FocusScope.of(context).unfocus();

    final input = _inputController.text.trim();
    if (input.isEmpty) {
      _showMessage('Please enter some text to translate.');
      return;
    }

    if (_isTranslating) return;

    if (_sourceLanguage == _targetLanguage) {
      _translationController.text = input;
      _showMessage('Source and target languages are the same.');
      return;
    }

    setState(() => _isTranslating = true);
    _translationController.clear();

    try {
      final result = await _translationService.translate(
        text: input,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
      );

      if (!mounted) return;
      _translationController.text = result;
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Translation failed. Check your internet connection; the first use may need to download language models.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTranslating = false);
      }
    }
  }

  Future<void> _copyTranslation() async {
    final translatedText = _translationController.text.trim();

    if (translatedText.isEmpty) {
      _showMessage('There is no translated text to copy.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: translatedText));

    if (!mounted) {
      return;
    }

    _showMessage('Translation copied.');
  }

  bool get _usesRightToLeftText {
    return _targetLanguage == 'Urdu' || _targetLanguage == 'Arabic';
  }

  @override
  void dispose() {
    _inputController.dispose();
    _translationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF4F9FF);

    final surfaceColor = isDark
        ? const Color(0xFF071A38)
        : const Color(0xFFFFFFFF);

    final inputColor = isDark
        ? const Color(0xFF0A234A)
        : const Color(0xFFF8FBFF);

    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: backgroundColor,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(Icons.arrow_back_rounded, color: primaryText),
          ),
          title: Text(
            'Type & Translate',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Choose languages',
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _LanguageSelector(
                              label: 'From',
                              value: _sourceLanguage,
                              languages: _languages,
                              surfaceColor: surfaceColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                              borderColor: borderColor,
                              onChanged: (language) {
                                if (_isTranslating) return;
                                setState(() {
                                  _sourceLanguage = language;
                                  _translationController.clear();
                                });
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDDF8F5),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: IconButton(
                                tooltip: 'Swap languages',
                                onPressed: _isTranslating
                                    ? null
                                    : _swapLanguages,
                                icon: const Icon(
                                  Icons.swap_horiz_rounded,
                                  color: Color(0xFF00AFA5),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: _LanguageSelector(
                              label: 'To',
                              value: _targetLanguage,
                              languages: _languages,
                              surfaceColor: surfaceColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                              borderColor: borderColor,
                              onChanged: (language) {
                                if (_isTranslating) return;
                                setState(() {
                                  _targetLanguage = language;
                                  _translationController.clear();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: borderColor),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1000235A),
                              blurRadius: 20,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Enter text',
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _inputController,
                                  builder: (context, value, child) {
                                    return Text(
                                      '${value.text.length}/500',
                                      style: TextStyle(
                                        color: secondaryText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  tooltip: 'Clear text',
                                  onPressed: _isTranslating
                                      ? null
                                      : _clearInput,
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: secondaryText,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _inputController,
                              readOnly: _isTranslating,
                              onChanged: (_) {
                                _translationController.clear();
                              },
                              minLines: 7,
                              maxLines: null,
                              maxLength: 500,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 15,
                                height: 1.5,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Type your text here...',
                                hintStyle: TextStyle(color: secondaryText),
                                counterText: '',
                                filled: true,
                                fillColor: inputColor,
                                contentPadding: const EdgeInsets.all(16),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF00AFA5),
                                    width: 1.7,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _isTranslating ? null : _translateText,
                        icon: _isTranslating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.translate_rounded),
                        label: Text(
                          _isTranslating ? 'Translating...' : 'Translate',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00AFA5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: borderColor),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1000235A),
                              blurRadius: 20,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Translation',
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  _targetLanguage,
                                  style: const TextStyle(
                                    color: Color(0xFF00AFA5),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  tooltip: 'Copy translation',
                                  onPressed: _copyTranslation,
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    color: Color(0xFF00AFA5),
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              constraints: const BoxConstraints(minHeight: 160),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: inputColor,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: borderColor),
                              ),
                              child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _translationController,
                                builder: (context, value, child) {
                                  if (value.text.trim().isEmpty) {
                                    return Text(
                                      'Your translation will appear here...',
                                      style: TextStyle(
                                        color: secondaryText,
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    );
                                  }

                                  return SelectableText(
                                    value.text,
                                    textDirection: _usesRightToLeftText
                                        ? TextDirection.rtl
                                        : TextDirection.ltr,
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF073336)
                              : const Color(0xFFF2FCFB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF126064)
                                : const Color(0xFFCDEDEA),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFF00AFA5),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                'Free on-device translation. First use may download language models.',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({
    required this.label,
    required this.value,
    required this.languages,
    required this.surfaceColor,
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> languages;
  final Color surfaceColor;
  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(16),
              dropdownColor: surfaceColor,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: secondaryText,
              ),
              style: TextStyle(
                color: primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              items: languages.map((language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (language) {
                if (language != null) {
                  onChanged(language);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
