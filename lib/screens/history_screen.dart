import 'package:flutter/material.dart';

import '../models/saved_scan.dart';
import '../services/saved_scan_repository.dart';
import '../widgets/app_navigation.dart';
import '../widgets/auth_scope.dart';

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

  Future<void> _openTranslation(SavedScan record) async {
    final uid = AuthScope.of(context).currentUser?.uid ?? _uid;
    if (uid == null) {
      _showMessage('Please sign in again to open History.');
      return;
    }

    await Navigator.of(context).pushNamed(
      AppRouteNames.typeTranslate,
      arguments: record,
    );
  }

  Future<void> _confirmDelete(SavedScan record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete history item?'),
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
      _showMessage('Please sign in again to delete this History item.');
      return;
    }

    setState(() => _deletingIds.add(record.id));

    try {
      await _repository.delete(uid, record.id);
      if (mounted) {
        _showMessage('History item deleted.');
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

    return records.where((record) {
      final matchesQuery =
          query.isEmpty ||
              record.title.toLowerCase().contains(query) ||
              record.content.toLowerCase().contains(query) ||
              (record.translatedText?.toLowerCase().contains(query) ?? false) ||
              (record.sourceLanguage?.toLowerCase().contains(query) ?? false) ||
              (record.targetLanguage?.toLowerCase().contains(query) ?? false);

      final matchesCategory =
          _categoryFilter == null || record.category == _categoryFilter;

      final matchesStatus =
          _statusFilter == null || record.status == _statusFilter;

      return matchesQuery && matchesCategory && matchesStatus;
    }).toList(growable: false);
  }

  void _retryStream() {
    final uid = _uid;
    if (uid == null) return;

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
                    onSelected: (_) {
                      setState(() {
                        _categoryFilter = _categoryFilter == category
                            ? null
                            : category;
                      });
                    },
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
                onSelected: (_) {
                  setState(() {
                    _statusFilter =
                    _statusFilter == status ? null : status;
                  });
                },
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
        message: 'Sign in to view your private translation History.',
      );
    }

    return StreamBuilder<List<SavedScan>>(
      stream: _recordsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _HistoryStatePanel(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load History',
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
          return const _HistoryStatePanel(
            icon: Icons.history_rounded,
            title: 'No History yet',
            message:
            'Completed translations will appear here automatically. '
                'Tap a History item to translate it again.',
          );
        }

        final visibleRecords = _applyFilters(records);
        if (visibleRecords.isEmpty) {
          return const _HistoryStatePanel(
            icon: Icons.search_off_rounded,
            title: 'No matching records',
            message: 'Try another search or change the selected filters.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: visibleRecords.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final record = visibleRecords[index];

            return _HistoryCard(
              record: record,
              isDeleting: _deletingIds.contains(record.id),
              onTap: () => _openTranslation(record),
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
        title: const Text('History'),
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
                  hintText: 'Search text or language',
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
                      'Translations are saved automatically',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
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
      bottomNavigationBar: const AppBottomNavigationBar(
        currentDestination: AppDestination.history,
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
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

    final subtitle = record.hasTranslation
        ? '${record.sourceLanguage} → ${record.targetLanguage}'
        : '${record.category.label} · ${record.source.label}';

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
                      record.hasTranslation
                          ? Icons.translate_rounded
                          : record.source == SavedScanSource.typed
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
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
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
                    tooltip: 'Delete History item',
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
                'Original',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                record.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.45,
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (record.hasTranslation) ...[
                const SizedBox(height: 12),
                Text(
                  'Translation',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.translatedText!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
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
              const SizedBox(height: 8),
              Text(
                'Tap to translate again',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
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
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 20),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}