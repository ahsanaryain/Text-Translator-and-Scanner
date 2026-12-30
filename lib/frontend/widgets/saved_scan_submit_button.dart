import 'package:flutter/material.dart';

class SavedScanSubmitButton extends StatelessWidget {
  const SavedScanSubmitButton({
    required this.isSaving,
    required this.isEditing,
    required this.onPressed,
    super.key,
  });
  final bool isSaving;
  final bool isEditing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    key: const ValueKey('saved-scan-submit'),
    onPressed: isSaving ? null : onPressed,
    icon: isSaving
        ? const SizedBox(width: 18, height: 18,
            child: CircularProgressIndicator(strokeWidth: 2))
        : Icon(isEditing ? Icons.save_rounded : Icons.bookmark_add_rounded),
    label: Text(isSaving ? 'Saving…' : isEditing ? 'Save changes' : 'Save scan'),
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
  );
}
