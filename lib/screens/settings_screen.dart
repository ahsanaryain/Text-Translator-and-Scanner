import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/app_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<String> _languages = [
    'English',
    'Urdu',
    'Arabic',
    'Hindi',
    'Spanish',
    'French',
    'German',
  ];

  String _defaultSourceLanguage = 'English';
  String _defaultTargetLanguage = 'Urdu';
  String _appLanguage = 'English';
  bool _saveToHistory = true;
  bool _autoDetectLanguage = true;

  void _swapDefaultLanguages() {
    setState(() {
      final previousSource = _defaultSourceLanguage;
      _defaultSourceLanguage = _defaultTargetLanguage;
      _defaultTargetLanguage = previousSource;
    });
  }

  Future<void> _clearCache() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear cache?'),
          content: const Text(
            'Temporary scanned images and cached data will be removed when backend storage is connected.',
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

    _showMessage('Cache clearing will be connected in the backend phase.');
  }

  void _openAboutApp() {
    Navigator.of(context).pushNamed(AppRouteNames.about);
  }

  void _showHelpMessage() {
    _showMessage('Help & Support will be connected later.');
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
                                  onChanged: (language) {
                                    setState(() {
                                      _defaultSourceLanguage = language;
                                    });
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
                                    onPressed: _swapDefaultLanguages,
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
                                  onChanged: (language) {
                                    setState(() {
                                      _defaultTargetLanguage = language;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Divider(color: borderColor, height: 1),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            activeTrackColor: const Color(0xFF00AFA5),
                            title: Text(
                              'Auto-detect language',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Detect the source language automatically.',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                            value: _autoDetectLanguage,
                            onChanged: (value) {
                              setState(() {
                                _autoDetectLanguage = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SettingsSectionHeader(
                      icon: Icons.language_rounded,
                      title: 'Application',
                      description:
                          'Control the language and behavior of the app.',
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
                          _LanguageDropdown(
                            label: 'App Language',
                            value: _appLanguage,
                            languages: _languages,
                            inputColor: inputColor,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            borderColor: borderColor,
                            onChanged: (language) {
                              setState(() {
                                _appLanguage = language;
                              });

                              _showMessage(
                                'App localization will be connected later.',
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Divider(color: borderColor, height: 1),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            activeTrackColor: const Color(0xFF087BFF),
                            title: Text(
                              'Save results to History',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Automatically save scans and translations.',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                            value: _saveToHistory,
                            onChanged: (value) {
                              setState(() {
                                _saveToHistory = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SettingsSectionHeader(
                      icon: Icons.tune_rounded,
                      title: 'More Options',
                      description:
                          'Manage storage and learn more about the app.',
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
                            subtitle: 'Free up temporary storage space',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _clearCache,
                          ),
                          Divider(color: borderColor, height: 1, indent: 68),
                          _SettingsActionTile(
                            icon: Icons.info_outline_rounded,
                            iconColor: const Color(0xFF00AFA5),
                            title: 'About App',
                            subtitle:
                                'Version, privacy, terms and contact details',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _openAboutApp,
                          ),
                          Divider(color: borderColor, height: 1, indent: 68),
                          _SettingsActionTile(
                            icon: Icons.help_outline_rounded,
                            iconColor: const Color(0xFFFF9F1C),
                            title: 'Help & Support',
                            subtitle: 'Get assistance with the application',
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                            onTap: _showHelpMessage,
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
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> languages;
  final Color inputColor;
  final Color primaryText;
  final Color secondaryText;
  final Color borderColor;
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
              onChanged: (language) {
                if (language != null) {
                  onChanged(language);
                }
              },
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
