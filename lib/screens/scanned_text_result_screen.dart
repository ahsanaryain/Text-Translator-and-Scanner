import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/saved_scan.dart';
import '../widgets/app_navigation.dart';
import '../widgets/auth_scope.dart';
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
  State<ScannedTextResultScreen> createState() =>
      _ScannedTextResultScreenState();
}

class _ScannedTextResultScreenState extends State<ScannedTextResultScreen> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.recognizedText.trim());
  }

  Future<void> _copyText() async {
    final text = _textController.text.trim();

    if (text.isEmpty) {
      _showMessage('There is no text to copy.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;
    _showMessage('Scanned text copied.');
  }

  Future<void> _translateText() async {
    final text = _textController.text.trim();

    if (text.isEmpty) {
      _showMessage('There is no text to translate.');
      return;
    }

    FocusScope.of(context).unfocus();

    await Navigator.of(context)
        .pushNamed(AppRouteNames.typeTranslate, arguments: text);
  }

  Future<void> _saveText() async {
    final text = _textController.text.trim();

    if (text.isEmpty) {
      _showMessage('There is no text to save.');
      return;
    }

    final signedInUser = AuthScope.of(context).currentUser;
    if (signedInUser == null) {
      _showMessage('Please sign in again before saving scanned text.');
      return;
    }

    final didSave = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => SavedScanFormScreen(
          uid: signedInUser.uid,
          initialContent: text,
          initialSource: widget.source,
        ),
      ),
    );

    if (!mounted) return;
    if (didSave == true) {
      _showMessage('Scanned text saved to History.');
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

  @override
  void dispose() {
    _textController.dispose();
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

    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    final inputColor = isDark
        ? const Color(0xFF0A234A)
        : const Color(0xFFF8FBFF);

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
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(Icons.arrow_back_rounded, color: primaryText),
          ),
          title: Text(
            'Scanned Text',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Copy text',
              onPressed: _copyText,
              icon: const Icon(Icons.copy_rounded, color: Color(0xFF087BFF)),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 190,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                      ),
                      child: Image.file(
                        File(widget.imagePath),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: secondaryText,
                              size: 48,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recognized text',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _textController,
                          builder: (context, value, child) {
                            return Text(
                              '${value.text.length} characters',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _textController,
                      minLines: 8,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        height: 1.5,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Recognized text will appear here...',
                        hintStyle: TextStyle(color: secondaryText),
                        filled: true,
                        fillColor: inputColor,
                        contentPadding: const EdgeInsets.all(18),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Color(0xFF087BFF),
                            width: 1.7,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit_note_rounded,
                            color: Color(0xFF087BFF),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Edit the recognized text before translating, copying, or saving it.',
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
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _translateText,
                      icon: const Icon(Icons.translate_rounded),
                      label: const Text('Translate Text'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00AFA5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.document_scanner_outlined),
                            label: const Text('Scan Again'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF087BFF),
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _saveText,
                            icon: const Icon(Icons.bookmark_add_rounded),
                            label: const Text('Save Text'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF087BFF),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
