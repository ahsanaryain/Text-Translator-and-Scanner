import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../models/saved_scan.dart';
import '../services/auth_service.dart';
import '../widgets/app_navigation.dart';
import '../widgets/auth_scope.dart';
import 'camera_scanner_screen.dart';
import 'scan_options_sheet.dart';
import 'scanned_text_result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Log out?'),
          content: const Text(
            'You will return to the Login screen. Your Firebase session will end on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || shouldLogout != true) {
      return;
    }

    try {
      await AuthScope.of(context).signOut();

      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on AuthFailure catch (error) {
      if (context.mounted) {
        _showMessage(context, error.message);
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'Logout failed. Please try again.');
      }
    }
  }

  Future<void> _openGalleryScanner(BuildContext context) async {
    try {
      final selectedImage = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (!context.mounted || selectedImage == null) {
        return;
      }

      final messenger = ScaffoldMessenger.of(context);

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            duration: Duration(minutes: 2),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.2,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(child: Text('Recognizing text from image...')),
              ],
            ),
          ),
        );

      final textRecognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );

      late final RecognizedText recognizedText;

      try {
        final inputImage = InputImage.fromFilePath(selectedImage.path);
        recognizedText = await textRecognizer.processImage(inputImage);
      } finally {
        await textRecognizer.close();
      }

      if (!context.mounted) {
        return;
      }

      messenger.hideCurrentSnackBar();

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) {
            return ScannedTextResultScreen(
              imagePath: selectedImage.path,
              recognizedText: recognizedText.text,
              source: SavedScanSource.gallery,
            );
          },
        ),
      );
    } on PlatformException {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      _showMessage(context, 'Gallery could not be opened. Please try again.');
    } catch (_) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      _showMessage(context, 'Text could not be recognized from this image.');
    }
  }

  Future<void> _openScanOptions(BuildContext context) async {
    final source = await showScanOptionsSheet(context);

    if (!context.mounted || source == null) {
      return;
    }

    if (source == ScanSource.camera) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) {
            return const CameraScannerScreen();
          },
        ),
      );

      return;
    }

    await _openGalleryScanner(context);
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthScope.of(context);
    final signedInUser = authService.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = MediaQuery.of(context).size.width < 410;

    final backgroundTop = isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF9FCFF);

    final backgroundBottom = isDark
        ? const Color(0xFF061C47)
        : const Color(0xFFEAF5FF);

    final primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final buttonBackground = isDark
        ? const Color(0xFF0B2856)
        : const Color(0xFFFFFFFF);

    final borderColor = isDark
        ? const Color(0xFF1D4A88)
        : const Color(0xFFD8E8FA);

    final navBackground = isDark
        ? const Color(0xFF07152F)
        : const Color(0xFFFFFFFF);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: navBackground,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    final actionCards = <Widget>[
      _ActionCard(
        title: 'Scan Text',
        description: 'Capture text from an image or directly from your camera.',
        actionLabel: 'Start scanning',
        icon: Icons.document_scanner_rounded,
        accentColor: const Color(0xFF087BFF),
        iconBackground: isDark
            ? const Color(0xFF103B78)
            : const Color(0xFFDCEEFF),
        cardColor: isDark ? const Color(0xFF0A234A) : const Color(0xFFF4F9FF),
        cardBorder: isDark ? const Color(0xFF194E91) : const Color(0xFFD2E7FF),
        primaryText: primaryText,
        secondaryText: secondaryText,
        onTap: () {
          _openScanOptions(context);
        },
      ),
      _ActionCard(
        title: 'Type & Translate',
        description: 'Write your text and translate it into another language.',
        actionLabel: 'Start typing',
        icon: Icons.translate_rounded,
        accentColor: const Color(0xFF00AFA5),
        iconBackground: isDark
            ? const Color(0xFF0A484A)
            : const Color(0xFFDDF8F5),
        cardColor: isDark ? const Color(0xFF073336) : const Color(0xFFF2FCFB),
        cardBorder: isDark ? const Color(0xFF126064) : const Color(0xFFCDEDEA),
        primaryText: primaryText,
        secondaryText: secondaryText,
        onTap: () {
          Navigator.of(context).pushNamed(AppRouteNames.typeTranslate);
        },
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundBottom,
        drawer: const AppNavigationDrawer(
          currentDestination: AppDestination.home,
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [backgroundTop, backgroundBottom],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Builder(
                            builder: (context) {
                              return _RoundIconButton(
                                icon: Icons.menu_rounded,
                                backgroundColor: buttonBackground,
                                borderColor: borderColor,
                                iconColor: primaryText,
                                tooltip: 'Menu',
                                onPressed: () {
                                  Scaffold.of(context).openDrawer();
                                },
                              );
                            },
                          ),
                          Expanded(
                            child: Text(
                              'Home',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _RoundIconButton(
                            icon: Icons.settings_outlined,
                            backgroundColor: buttonBackground,
                            borderColor: borderColor,
                            iconColor: primaryText,
                            tooltip: 'Settings',
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed(AppRouteNames.settings);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 38),
                      Center(
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: isDark
                                    ? const Color(0x770078FF)
                                    : const Color(0x440078FF),
                                blurRadius: 42,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logo_transparent.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Text Translator\nand Scanner',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 28,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Break language barriers with a tap!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SignedInCard(
                        name: signedInUser?.friendlyName ?? 'User',
                        email:
                            signedInUser?.identityLabel ?? 'Signed in securely',
                        initials: signedInUser?.initials ?? 'U',
                        backgroundColor: buttonBackground,
                        borderColor: borderColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        onLogout: () {
                          _confirmLogout(context);
                        },
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Choose an action',
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (isCompact)
                        Column(
                          children: [
                            actionCards[0],
                            const SizedBox(height: 14),
                            actionCards[1],
                          ],
                        )
                      else
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: actionCards[0]),
                              const SizedBox(width: 14),
                              Expanded(child: actionCards[1]),
                            ],
                          ),
                        ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: buttonBackground,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline_rounded,
                              color: Color(0xFF087BFF),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Scan an image or type text manually to begin.',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 13,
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
          ),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentDestination: AppDestination.home,
        ),
      ),
    );
  }
}

class _SignedInCard extends StatelessWidget {
  const _SignedInCard({
    required this.name,
    required this.email,
    required this.initials,
    required this.backgroundColor,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onLogout,
  });

  final String name;
  final String email;
  final String initials;
  final Color backgroundColor;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final identity = Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFDCEEFF),
                foregroundColor: const Color(0xFF087BFF),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Signed in as',
                      style: TextStyle(color: secondaryText, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: secondaryText, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          );

          final logoutButton = OutlinedButton.icon(
            key: const ValueKey('home-logout-button'),
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Log Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD92D20),
              side: const BorderSide(color: Color(0xFFF0B4AE)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [identity, const SizedBox(height: 12), logoutButton],
            );
          }

          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 12),
              logoutButton,
            ],
          );
        },
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: 23),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.icon,
    required this.accentColor,
    required this.iconBackground,
    required this.cardColor,
    required this.cardBorder,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  final String title;
  final String description;
  final String actionLabel;
  final IconData icon;
  final Color accentColor;
  final Color iconBackground;
  final Color cardColor;
  final Color cardBorder;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 210),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1200235A),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: accentColor, size: 27),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      actionLabel,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: accentColor,
                      size: 19,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
