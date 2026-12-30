import 'package:flutter/material.dart';

import '../../backend/scans/saved_scan.dart';
import '../../backend/scans/saved_scan_types.dart';

class SavedScanCard extends StatelessWidget {
  const SavedScanCard({
    required this.record,
    required this.isDeleting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });
  final SavedScan record;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(15), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(child: Icon(record.source == SavedScanSource.typed
              ? Icons.text_fields_rounded : Icons.document_scanner_outlined)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(record.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${record.category.label} · ${record.source.label} · ${record.status.label}',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall),
            ])),
            IconButton(tooltip: 'Edit saved scan', onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined)),
            if (record.isFavorite) Icon(Icons.star_rounded, color: colors.tertiary),
            IconButton(tooltip: 'Delete saved scan', onPressed: isDeleting ? null : onDelete,
              icon: isDeleting ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.delete_outline_rounded)),
          ]),
          const SizedBox(height: 10),
          Text(record.content, maxLines: 3, overflow: TextOverflow.ellipsis),
          if (record.hasTranslation) ...[
            const SizedBox(height: 10),
            Text('${record.sourceLanguage} → ${record.targetLanguage}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(record.translatedText!, maxLines: 3,
              overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            _pill(context, Icons.low_priority_rounded, 'Priority ${record.priority}'),
            _pill(context, Icons.text_snippet_outlined, '${record.wordCount} words'),
            _pill(context, Icons.schedule_rounded, _formatDate(record.updatedAt)),
          ]),
        ],
      )),
    ));
  }

  Widget _pill(BuildContext context, IconData icon, String text) => Chip(
    avatar: Icon(icon, size: 15), label: Text(text), visualDensity: VisualDensity.compact);

  String _formatDate(DateTime? date) {
    if (date == null) return 'Just now';
    final value = date.toLocal();
    return '${value.day}/${value.month}/${value.year} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }
}
