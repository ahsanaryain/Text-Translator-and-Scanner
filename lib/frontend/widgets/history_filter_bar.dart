import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan_types.dart';
import '../view_models/history_view_model.dart';

class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({required this.viewModel, super.key});
  final HistoryViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(children: [
    SingleChildScrollView(scrollDirection: Axis.horizontal,
      child: Row(children: [
        ChoiceChip(label: const Text('All categories'),
          selected: viewModel.categoryFilter == null,
          onSelected: (_) => viewModel.setCategory(null)),
        ...SavedScanCategory.values.map((category) => Padding(
          padding: const EdgeInsets.only(left: 6),
          child: ChoiceChip(label: Text(category.label),
            selected: viewModel.categoryFilter == category,
            onSelected: (_) => viewModel.setCategory(
              viewModel.categoryFilter == category ? null : category)),
        )),
      ])),
    const SizedBox(height: 4),
    Wrap(spacing: 7, children: [
      ChoiceChip(label: const Text('Any status'),
        selected: viewModel.statusFilter == null,
        onSelected: (_) => viewModel.setStatus(null)),
      ...SavedScanStatus.values.map((status) => ChoiceChip(
        label: Text(status.label), selected: viewModel.statusFilter == status,
        onSelected: (_) => viewModel.setStatus(
          viewModel.statusFilter == status ? null : status))),
    ]),
  ]);
}
