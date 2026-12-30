import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan.dart';
import '../view_models/history_view_model.dart';
import 'history_state_panel.dart';
import 'saved_scan_card.dart';

class HistoryRecordsView extends StatelessWidget {
  const HistoryRecordsView({
    required this.viewModel,
    required this.onAdd,
    required this.onEdit,
    required this.onTranslate,
    required this.onDelete,
    super.key,
  });
  final HistoryViewModel viewModel;
  final VoidCallback onAdd;
  final ValueChanged<SavedScan> onEdit;
  final ValueChanged<SavedScan> onTranslate;
  final ValueChanged<SavedScan> onDelete;

  @override
  Widget build(BuildContext context) {
    final stream = viewModel.recordsStream;
    if (stream == null) return const HistoryStatePanel(
      icon: Icons.lock_outline_rounded, title: 'Sign in required',
      message: 'Sign in to view and manage your private saved scans.');
    return StreamBuilder<List<SavedScan>>(stream: stream, builder: (context, snapshot) {
      if (snapshot.hasError) return HistoryStatePanel(
        icon: Icons.cloud_off_rounded, title: 'Could not load saved scans',
        message: 'Check your connection and Firestore access, then try again.',
        action: FilledButton.tonalIcon(onPressed: viewModel.retry,
          icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final records = snapshot.data!;
      if (records.isEmpty) return HistoryStatePanel(
        icon: Icons.bookmarks_outlined, title: 'No saved scans yet',
        message: 'Save recognized text or create a record to get started.',
        action: FilledButton.icon(onPressed: onAdd,
          icon: const Icon(Icons.add_rounded), label: const Text('Add saved scan')));
      final visible = viewModel.filter(records);
      if (visible.isEmpty) return const HistoryStatePanel(
        icon: Icons.search_off_rounded, title: 'No matching records',
        message: 'Try another search or change the selected filters.');
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: visible.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final record = visible[index];
          return SavedScanCard(
            record: record,
            isDeleting: viewModel.deletingIds.contains(record.id),
            onTap: () => onTranslate(record),
            onEdit: () => onEdit(record),
            onDelete: () => onDelete(record),
          );
        },
      );
    });
  }
}
