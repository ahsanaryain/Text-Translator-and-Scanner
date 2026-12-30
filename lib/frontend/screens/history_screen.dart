import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_types.dart';
import '../view_models/history_view_model.dart';
import '../widgets/app_bottom_navigation_bar.dart';
import '../widgets/app_navigation_drawer.dart';
import '../widgets/auth_scope.dart';
import '../widgets/history_filter_bar.dart';
import '../widgets/history_records_view.dart';
import '../app/app_routes.dart';
import 'saved_scan_form_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();
  final _viewModel = HistoryViewModel();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel.setUser(AuthScope.of(context).currentUser?.uid);
  }

  Future<void> _openForm({SavedScan? record, String? text,
    SavedScanSource source = SavedScanSource.typed}) async {
    final uid = _viewModel.uid;
    if (uid == null) {
      _message('Please sign in again to manage saved scans.');
      return;
    }
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute<bool>(
      builder: (_) => SavedScanFormScreen(uid: uid, record: record,
        initialContent: text, initialSource: source)));
    if (mounted && saved == true) _message(record == null ? 'Saved scan added.' : 'Saved scan updated.');
  }

  Future<void> _translateRecord(SavedScan record) async {
    await Navigator.of(context).pushNamed(AppRouteNames.typeTranslate,
      arguments: <String, Object?>{
        'record': record,
        'source': record.source,
      });
  }

  Future<void> _delete(SavedScan record) async {
    final confirmed = await showDialog<bool>(context: context, builder: (dialog) => AlertDialog(
      title: const Text('Delete saved scan?'),
      content: Text('“${record.title}” will be permanently removed from History.'),
      actions: [TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Delete'))],
    ));
    if (!mounted || confirmed != true) return;
    final deleted = await _viewModel.delete(record);
    if (!mounted) return;
    _message(deleted ? 'Saved scan deleted.' : _viewModel.errorMessage ?? 'Delete failed.');
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  @override
  void dispose() {
    _search.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => Scaffold(
      drawer: const AppNavigationDrawer(currentDestination: AppDestination.history),
      appBar: AppBar(title: const Text('History'), actions: [
        IconButton(tooltip: 'Add saved scan', onPressed: () => _openForm(),
          icon: const Icon(Icons.add_rounded)),
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 6), child: TextField(
          controller: _search, onChanged: _viewModel.updateSearch,
          decoration: InputDecoration(hintText: 'Search title or scanned text',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty ? null : IconButton(
              onPressed: () { _search.clear(); _viewModel.updateSearch(''); },
              icon: const Icon(Icons.close_rounded)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        )),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
          child: HistoryFilterBar(viewModel: _viewModel)),
        Expanded(child: HistoryRecordsView(viewModel: _viewModel,
          onAdd: () => _openForm(), onEdit: (record) => _openForm(record: record),
          onTranslate: _translateRecord, onDelete: _delete)),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded), label: const Text('Add saved scan')),
      bottomNavigationBar: const AppBottomNavigationBar(currentDestination: AppDestination.history),
    ),
  );
}
