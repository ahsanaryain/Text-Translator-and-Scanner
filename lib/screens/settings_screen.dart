import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../services/translation_preferences.dart';
import '../widgets/app_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TranslationPreferences _translationPreferences =
      TranslationPreferences();

  late String _defaultSourceLanguage;
  late String _defaultTargetLanguage;

  bool _isLoadingDefaults = true;
  bool _isSavingDefaults = false;

  List<String> get _languages => TranslationPreferences.supportedLanguages;

  @override
  void initState() {
    super.initState();
    _defaultSourceLanguage = 'English';
    _defaultTargetLanguage = 'Urdu';
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    try {
      final defaults = await _translationPreferences.loadDefaults();

      if (!mounted) {
        return;
      }

      setState(() {
        _defaultSourceLanguage = defaults.sourceLanguage;
        _defaultTargetLanguage = defaults.targetLanguage;
        _isLoadingDefaults = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingDefaults = false;
      });

      _showMessage(
        'Could not load saved language preferences. Using English and Urdu.',
      );
    }
  }

  Future<void> _saveDefaultLanguages({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (_isLoadingDefaults || _isSavingDefaults) {
      return;
    }

    final previousSourceLanguage = _defaultSourceLanguage;
    final previousTargetLanguage = _defaultTargetLanguage;

    setState(() {
      _defaultSourceLanguage = sourceLanguage;
      _defaultTargetLanguage = targetLanguage;
      _isSavingDefaults = true;
    });

    try {
      await _translationPreferences.saveDefaults(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      if (!mounted) {
        return;
      }

      _showMessage('Default translation languages saved.');
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _defaultSourceLanguage = previousSourceLanguage;
        _defaultTargetLanguage = previousTargetLanguage;
      });

      _showMessage('Could not save language preferences. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSavingDefaults = false;
        });
      }
    }
  }

  void _swapDefaultLanguages() {
    _saveDefaultLanguages(
      sourceLanguage: _defaultTargetLanguage,
      targetLanguage: _defaultSourceLanguage,
    );
  }

  Future<void> _clearCache() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear temporary cache?'),
          content: const Text(
            'This removes temporary files only. Your translations and History '
            'entries will not be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Clear cache'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldClear != true) {
      return;
    }

    try {
      final temporaryDirectory = await getTemporaryDirectory();

      if (!await temporaryDirectory.exists()) {
        if (mounted) {
          _showMessage(
            'Temporary cache is already empty. History was not affected.',
          );
        }
        return;
      }

      var removedCount = 0;
      var failedCount = 0;

      await for (final entity in temporaryDirectory.list(followLinks: false)) {
        try {
          await entity.delete(recursive: true);
          removedCount++;
        } catch (_) {
          failedCount++;
        }
      }

      if (!mounted) {
        return;
      }

      if (failedCount == 0 && removedCount == 0) {
        _showMessage(
          'Temporary cache is already empty. History was not affected.',
        );
      } else if (failedCount == 0) {
        _showMessage('Temporary cache cleared. History was not affected.');
      } else if (removedCount > 0) {
        _showMessage(
          'Some temporary files could not be removed. History was not affected.',
        );
      } else {
        _showMessage(
          'Could not clear temporary cache. History was not affected.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Could not clear temporary cache. History was not affected.',
        );
      }
    }
  }

  void _openAboutApp() {
    Navigator.of(context).pushNamed(AppRouteNames.about);
  }

  void _openHelp() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Help & Support'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _HelpEntry(
                    question: 'How do I translate scanned text?',
                    answer:
                        'Open Scan Text, take a photo or choose an image from '
                        'Gallery, review the recognized text, then choose '
                        'Translate.',
                  ),
                  _HelpEntry(
                    question: 'Why can the first translation take longer?',
                    answer:
                        'The on-device translation model may need to download '
                        'the selected language models the first time.',
                  ),
                  _HelpEntry(
                    question: 'Where are completed translations saved?',
                    answer:
                        'Successful translations are saved to History when '
                        'you are signed in with a verified account.',
                  ),
                  _HelpEntry(
                    question: 'What does Clear Cache remove?',
                    answer:
                        'It removes temporary local files only. It does not '
                        'delete your Firestore History entries.',
                  ),
                  _HelpEntry(
                    question: 'How do I contact support?',
                    answer:
                        'This build has no official support email configured. '
                        'Use the official contact channel provided by your '
                        'course or project team.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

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
    final inputColor = isDark
        ? const Color(0xFF0A234A)
        : const Color(0xFFF8FBFF);
    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);
    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);
    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: surfaceColor,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    final languageControlsEnabled = !_isLoadingDefaults && !_isSavingDefaults;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor,
        drawer: const AppNavigationDrawer(
          currentDestination: AppDestination.settings,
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
            'Settings',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SettingsSectionHeader(
                      icon: Icons.translate_rounded,
                      title: 'Language Preferences',
                      description:
                          'Choose the default languages used for translation.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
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
                          Text(
                            'Default languages',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (_isLoadingDefaults || _isSavingDefaults) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF00AFA5),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  _isLoadingDefaults
                                      ? 'Loading saved preferences...'
                                      : 'Saving preferences...',
                                  style: TextStyle(
                                    color: secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 13),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _LanguageDropdown(
                                  label: 'From',
                                  value: _defaultSourceLanguage,
                                  languages: _languages,
                                  inputColor: inputColor,
                                  primaryText: primaryText,
                                  secondaryText: secondaryText,
                                  borderColor: borderColor,
                                  enabled: languageControlsEnabled,
                                  onChanged: (language) {
                                    _saveDefaultLanguages(
                                      sourceLanguage: language,
                                      targetLanguage: _defaultTargetLanguage,
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(9, 0, 9, 5),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF0A484A)
                                        : const Color(0xFFDDF8F5),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: IconButton(
                                    tooltip: 'Swap languages',
                                    onPressed: languageControlsEnabled
                                        ? _swapDefaultLanguages
                                        : null,
                                    icon: const Icon(
                                      Icons.swap_horiz_rounded,
                                      color: Color(0xFF00AFA5),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _LanguageDropdown(
                                  label: 'To',
                                  value: _defaultTargetLanguage,
                                  languages: _languages,
                                  inputColor: inputColor,
                                  primaryText: primaryText,
                                  secondaryText: secondaryText,
                                  borderColor: borderColor,
                                  enabled: languageControlsEnabled,
                                  onChanged: (language) {
                                    _saveDefaultLanguages(
                                      sourceLanguage: _defaultSourceLanguage,
                                      targetLanguage: language,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Changes are saved automatically and used when '
                            'you start a new translation.',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SettingsSectionHeader(
                      icon: Icons.history_rounded,
                      title: 'History',
                      description:
                          'Successful translations are added automatically.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.cloud_done_outlined,
                            color: Color(0xFF00AFA5),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Completed translations are saved to History '
                              'when you are signed in. This behavior is always '
                              'on; there is no setting that disables it.',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SettingsSectionHeader(
                      icon: Icons.tune_rounded,
                      title: 'More Options',
                      description:
                          'Manage temporary storage and learn about the app.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(22),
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
                        children: [
                          _SettingsActionTile(
                            icon: Icons.cleaning_services_outlined,
                            iconColor: const Color(0xFF087BFF),
                            title: 'Clear Cache',
                            subtitle: 'Remove temporary files; keep History',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _clearCache,
                          ),
                          Divider(color: borderColor, height: 1, indent: 68),
                          _SettingsActionTile(
                            icon: Icons.info_outline_rounded,
                            iconColor: const Color(0xFF00AFA5),
                            title: 'About App',
                            subtitle: 'Version, Privacy Policy and Terms',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _openAboutApp,
                          ),
                          Divider(color: borderColor, height: 1, indent: 68),
                          _SettingsActionTile(
                            icon: Icons.help_outline_rounded,
                            iconColor: const Color(0xFFFF9F1C),
                            title: 'Help & FAQ',
                            subtitle: 'Answers to common questions',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _openHelp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentDestination: AppDestination.settings,
        ),
      ),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({
    required this.icon,
    required this.title,
    required this.description,
    required this.primaryText,
    required this.secondaryText,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color primaryText;
  final Color secondaryText;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFDCEEFF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: const Color(0xFF087BFF), size: 22),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({
    required this.label,
    required this.value,
    required this.languages,
    required this.inputColor,
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> languages;
  final Color inputColor;
  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: inputColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(15),
              dropdownColor: inputColor,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: secondaryText,
              ),
              style: TextStyle(
                color: primaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: languages.map((language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: enabled
                  ? (language) {
                      if (language != null) {
                        onChanged(language);
                      }
                    }
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: iconColor, size: 21),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: secondaryText, fontSize: 11, height: 1.35),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        color: secondaryText,
        size: 15,
      ),
    );
  }
}

class _HelpEntry extends StatelessWidget {
  const _HelpEntry({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            answer,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.75),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
