import 'package:flutter/material.dart';

import '../models/saved_scan.dart';
import '../services/saved_scan_repository.dart';
import '../widgets/app_navigation.dart';
import '../widgets/auth_scope.dart';
import 'saved_scan_form_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final SavedScanRepository _repository = SavedScanRepository();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _deletingIds = <String>{};

  String? _uid;
  Stream<List<SavedScan>>? _recordsStream;
  SavedScanCategory? _categoryFilter;
  SavedScanStatus? _statusFilter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = AuthScope.of(context).currentUser?.uid;

    if (uid != _uid) {
      _uid = uid;
      _recordsStream = uid == null ? null : _repository.watchForUser(uid);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({
    SavedScan? record,
    String? initialContent,
    SavedScanSource source = SavedScanSource.typed,
  }) async {
    final uid = AuthScope.of(context).currentUser?.uid ?? _uid;
    if (uid == null) {
      _showMessage('Please sign in again to manage saved scans.');
      return;
    }

    final didSave = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => SavedScanFormScreen(
          uid: uid,
          record: record,
          initialContent: initialContent,
          initialSource: source,
        ),
      ),
    );

    if (!mounted || didSave != true) {
      return;
    }
    _showMessage(record == null ? 'Saved scan added.' : 'Saved scan updated.');
  }

  Future<void> _confirmDelete(SavedScan record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete saved scan?'),
          content: Text(
            '“${record.title}” will be permanently removed from your History.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldDelete != true) {
      return;
    }

    final uid = AuthScope.of(context).currentUser?.uid ?? _uid;
    if (uid == null) {
      _showMessage('Please sign in again to delete this saved scan.');
      return;
    }

    setState(() => _deletingIds.add(record.id));
    try {
      await _repository.delete(uid, record.id);
      if (mounted) {
        _showMessage('Saved scan deleted.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage(SavedScanRepository.friendlyMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _deletingIds.remove(record.id));
      }
    }
  }

  List<SavedScan> _applyFilters(List<SavedScan> records) {
    final query = _searchController.text.trim().toLowerCase();

    return records
        .where((record) {
          final matchesQuery =
              query.isEmpty ||
              record.title.toLowerCase().contains(query) ||
              record.content.toLowerCase().contains(query);
          final matchesCategory =
              _categoryFilter == null || record.category == _categoryFilter;
          final matchesStatus =
              _statusFilter == null || record.status == _statusFilter;

          return matchesQuery && matchesCategory && matchesStatus;
        })
        .toList(growable: false);
  }

  void _retryStream() {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    setState(() {
      _recordsStream = _repository.watchForUser(uid);
    });
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Widget _buildFilterChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All categories'),
                selected: _categoryFilter == null,
                onSelected: (_) => setState(() => _categoryFilter = null),
              ),
              const SizedBox(width: 8),
              ...SavedScanCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: _categoryFilter == category,
                    onSelected: (_) => setState(() {
                      _categoryFilter = _categoryFilter == category
                          ? null
                          : category;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Any status'),
              selected: _statusFilter == null,
              onSelected: (_) => setState(() => _statusFilter = null),
            ),
            ...SavedScanStatus.values.map(
              (status) => ChoiceChip(
                label: Text(status.label),
                selected: _statusFilter == status,
                onSelected: (_) => setState(() {
                  _statusFilter = _statusFilter == status ? null : status;
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecords() {
    if (_recordsStream == null) {
      return const _HistoryStatePanel(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'Sign in to view and manage your private saved scans.',
      );
    }

    return StreamBuilder<List<SavedScan>>(
      stream: _recordsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _HistoryStatePanel(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load saved scans',
            message: SavedScanRepository.friendlyMessage(snapshot.error!),
            action: FilledButton.tonalIcon(
              onPressed: _retryStream,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = snapshot.data!;
        if (records.isEmpty) {
          return _HistoryStatePanel(
            icon: Icons.bookmarks_outlined,
            title: 'No saved scans yet',
            message: 'Save recognized text from a scan, or add a record to get started.',
            action: FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add saved scan'),
            ),
          );
        }

        final visibleRecords = _applyFilters(records);
        if (visibleRecords.isEmpty) {
          return const _HistoryStatePanel(
            icon: Icons.search_off_rounded,
            title: 'No matching records',
            message: 'Try another search term or change the selected filters.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: visibleRecords.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final record = visibleRecords[index];
            return _SavedScanCard(
              record: record,
              isDeleting: _deletingIds.contains(record.id),
              onTap: () => _openForm(record: record),
              onDelete: () => _confirmDelete(record),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: const AppNavigationDrawer(
        currentDestination: AppDestination.history,
      ),
      appBar: AppBar(
        title: const Text('Saved Scans'),
        actions: [
          IconButton(
            tooltip: 'Add saved scan',
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search title or scanned text',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _buildFilterChips(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your records update live from Firestore',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                  if (_uid != null)
                    Text(
                      _searchController.text.isEmpty &&
                              _categoryFilter == null &&
                              _statusFilter == null
                          ? 'Newest first'
                          : 'Filtered',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _buildRecords()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add saved scan'),
      ),
      bottomNavigationBar: const AppBottomNavigationBar(
        currentDestination: AppDestination.history,
      ),
    );
  }
}

class _SavedScanCard extends StatelessWidget {
  const _SavedScanCard({
    required this.record,
    required this.isDeleting,
    required this.onTap,
    required this.onDelete,
  });

  final SavedScan record;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: Icon(
                      record.source == SavedScanSource.typed
                          ? Icons.text_fields_rounded
                          : Icons.document_scanner_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${record.category.label} · ${record.source.label} · ${record.status.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (record.isFavorite)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(Icons.star_rounded, color: colors.tertiary),
                    ),
                  IconButton(
                    tooltip: 'Delete saved scan',
                    onPressed: isDeleting ? null : onDelete,
                    icon: isDeleting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                record.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.45, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetadataPill(
                    icon: Icons.low_priority_rounded,
                    label: 'Priority ${record.priority}',
                  ),
                  _MetadataPill(
                    icon: Icons.text_snippet_outlined,
                    label: '${record.wordCount} words',
                  ),
                  _MetadataPill(
                    icon: Icons.schedule_rounded,
                    label: _formatTimestamp(record.updatedAt),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime? value) {
    if (value == null) {
      return 'Just now';
    }

    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} $hour:$minute';
  }
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _HistoryStatePanel extends StatelessWidget {
  const _HistoryStatePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 54, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant, height: 1.45),
              ),
              if (action != null) ...[const SizedBox(height: 20), action!],
            ],
          ),
        ),
      ),
    );
  }
}
