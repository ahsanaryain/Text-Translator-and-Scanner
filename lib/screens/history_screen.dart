import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/app_navigation.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final List<_HistoryEntry> _entries = [
    const _HistoryEntry(
      originalText: 'Hello, how are you?',
      translatedText: 'آپ کیسے ہیں؟',
      sourceLanguage: 'English',
      targetLanguage: 'Urdu',
      time: 'Today, 10:24 AM',
      type: _HistoryEntryType.text,
    ),
    const _HistoryEntry(
      originalText: 'Education is the key to a better future.',
      translatedText: 'تعلیم بہتر مستقبل کی کنجی ہے۔',
      sourceLanguage: 'English',
      targetLanguage: 'Urdu',
      time: 'Today, 9:42 AM',
      type: _HistoryEntryType.image,
    ),
    const _HistoryEntry(
      originalText: 'Well done!',
      translatedText: 'بہت خوب!',
      sourceLanguage: 'English',
      targetLanguage: 'Urdu',
      time: 'Yesterday, 6:15 PM',
      type: _HistoryEntryType.text,
    ),
    const _HistoryEntry(
      originalText: 'Good morning',
      translatedText: 'صبح بخیر',
      sourceLanguage: 'English',
      targetLanguage: 'Urdu',
      time: 'Yesterday, 8:05 AM',
      type: _HistoryEntryType.image,
    ),
  ];

  _HistoryFilter _selectedFilter = _HistoryFilter.all;

  List<_HistoryEntry> get _filteredEntries {
    switch (_selectedFilter) {
      case _HistoryFilter.all:
        return List<_HistoryEntry>.unmodifiable(_entries);

      case _HistoryFilter.text:
        return _entries
            .where((entry) => entry.type == _HistoryEntryType.text)
            .toList(growable: false);

      case _HistoryFilter.images:
        return _entries
            .where((entry) => entry.type == _HistoryEntryType.image)
            .toList(growable: false);
    }
  }

  Future<void> _clearHistory() async {
    if (_entries.isEmpty) {
      _showMessage('History is already empty.');
      return;
    }

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear history?'),
          content: const Text(
            'This will remove all sample history entries from this screen.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldClear != true) {
      return;
    }

    setState(_entries.clear);
    _showMessage('History cleared.');
  }

  void _deleteEntry(_HistoryEntry entry) {
    setState(() {
      _entries.remove(entry);
    });

    _showMessage('History item removed.');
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

    final selectedFilterColor = isDark
        ? const Color(0xFF103B78)
        : const Color(0xFFDCEEFF);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: surfaceColor,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    final filteredEntries = _filteredEntries;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor,
        drawer: const AppNavigationDrawer(
          currentDestination: AppDestination.history,
        ),
        appBar: AppBar(
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: Builder(
            builder: (context) {
              return IconButton(
                tooltip: 'Menu',
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                icon: Icon(Icons.menu_rounded, color: primaryText),
              );
            },
          ),
          title: Text(
            'History',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Clear history',
              onPressed: _clearHistory,
              icon: Icon(Icons.delete_sweep_outlined, color: secondaryText),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _HistoryFilterChip(
                            label: 'All',
                            icon: Icons.apps_rounded,
                            isSelected: _selectedFilter == _HistoryFilter.all,
                            selectedColor: selectedFilterColor,
                            borderColor: borderColor,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onSelected: () {
                              setState(() {
                                _selectedFilter = _HistoryFilter.all;
                              });
                            },
                          ),
                          const SizedBox(width: 10),
                          _HistoryFilterChip(
                            label: 'Text',
                            icon: Icons.text_fields_rounded,
                            isSelected: _selectedFilter == _HistoryFilter.text,
                            selectedColor: selectedFilterColor,
                            borderColor: borderColor,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onSelected: () {
                              setState(() {
                                _selectedFilter = _HistoryFilter.text;
                              });
                            },
                          ),
                          const SizedBox(width: 10),
                          _HistoryFilterChip(
                            label: 'Images',
                            icon: Icons.image_outlined,
                            isSelected:
                                _selectedFilter == _HistoryFilter.images,
                            selectedColor: selectedFilterColor,
                            borderColor: borderColor,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onSelected: () {
                              setState(() {
                                _selectedFilter = _HistoryFilter.images;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recent activity',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${filteredEntries.length} items',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filteredEntries.isEmpty
                        ? _EmptyHistory(
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            borderColor: borderColor,
                            surfaceColor: surfaceColor,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            itemCount: filteredEntries.length,
                            separatorBuilder: (context, index) {
                              return const SizedBox(height: 12);
                            },
                            itemBuilder: (context, index) {
                              final entry = filteredEntries[index];

                              return _HistoryEntryCard(
                                entry: entry,
                                surfaceColor: surfaceColor,
                                primaryText: primaryText,
                                secondaryText: secondaryText,
                                borderColor: borderColor,
                                onDelete: () {
                                  _deleteEntry(entry);
                                },
                              );
                            },
                          ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    padding: const EdgeInsets.all(13),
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
                          size: 21,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Saved translations will be connected during the backend phase.',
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
        bottomNavigationBar: const AppBottomNavigationBar(
          currentDestination: AppDestination.history,
        ),
      ),
    );
  }
}

enum _HistoryFilter { all, text, images }

enum _HistoryEntryType { text, image }

class _HistoryEntry {
  const _HistoryEntry({
    required this.originalText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.time,
    required this.type,
  });

  final String originalText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final String time;
  final _HistoryEntryType type;
}

class _HistoryFilterChip extends StatelessWidget {
  const _HistoryFilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.selectedColor,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color selectedColor;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? selectedColor : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? const Color(0xFF087BFF) : secondaryText,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({
    required this.entry,
    required this.surfaceColor,
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.onDelete,
  });

  final _HistoryEntry entry;
  final Color surfaceColor;
  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isImage = entry.type == _HistoryEntryType.image;
    final accentColor = isImage
        ? const Color(0xFF00AFA5)
        : const Color(0xFF087BFF);

    final accentBackground = isImage
        ? const Color(0xFFDDF8F5)
        : const Color(0xFFDCEEFF);

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1000235A),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isImage ? Icons.image_outlined : Icons.text_fields_rounded,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isImage ? 'Image scan' : 'Typed text',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${entry.sourceLanguage}  →  ${entry.targetLanguage}',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete item',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: secondaryText,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            entry.originalText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: primaryText,
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: borderColor, height: 1),
          ),
          Text(
            entry.translatedText,
            textDirection: TextDirection.rtl,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: primaryText, fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Icon(Icons.schedule_rounded, color: secondaryText, size: 15),
              const SizedBox(width: 6),
              Text(
                entry.time,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.surfaceColor,
  });

  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
  final Color surfaceColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_toggle_off_rounded,
              color: Color(0xFF087BFF),
              size: 52,
            ),
            const SizedBox(height: 15),
            Text(
              'No history found',
              style: TextStyle(
                color: primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Your saved scans and translations will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
