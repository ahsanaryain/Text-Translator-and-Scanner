import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan_types.dart';
import '../view_models/saved_scan_form_view_model.dart';

class SavedScanMetadataFields extends StatelessWidget {
  const SavedScanMetadataFields({required this.viewModel, super.key});
  final SavedScanFormViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(children: [
    DropdownButtonFormField<SavedScanCategory>(
      key: const ValueKey('saved-scan-category'), initialValue: viewModel.category,
      decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
      items: SavedScanCategory.values.map((value) => DropdownMenuItem(
        value: value, child: Text(value.label))).toList(),
      onChanged: viewModel.isSaving ? null : (value) {
        if (value != null) viewModel.setCategory(value);
      }),
    const SizedBox(height: 12),
    DropdownButtonFormField<SavedScanSource>(
      key: const ValueKey('saved-scan-source'), initialValue: viewModel.source,
      decoration: const InputDecoration(labelText: 'Text source', border: OutlineInputBorder()),
      items: SavedScanSource.values.map((value) => DropdownMenuItem(
        value: value, child: Text(value.label))).toList(),
      onChanged: viewModel.isSaving ? null : (value) {
        if (value != null) viewModel.setSource(value);
      }),
    const SizedBox(height: 12),
    DropdownButtonFormField<SavedScanStatus>(
      key: const ValueKey('saved-scan-status'), initialValue: viewModel.status,
      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
      items: SavedScanStatus.values.map((value) => DropdownMenuItem(
        value: value, child: Text(value.label))).toList(),
      onChanged: viewModel.isSaving ? null : (value) {
        if (value != null) viewModel.setStatus(value);
      }),
    const SizedBox(height: 12),
    SwitchListTile.adaptive(key: const ValueKey('saved-scan-favorite'),
      title: const Text('Mark as favorite'), value: viewModel.isFavorite,
      onChanged: viewModel.isSaving ? null : viewModel.setFavorite),
  ]);

}
