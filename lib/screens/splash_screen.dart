import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _contentOpacity;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _contentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.72, curve: Curves.easeOut),
    );

    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
          ),
        );

    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 1.0, curve: Curves.easeInOut),
    );

    _controller.forward();

    // Navigation intentionally omitted.
    // Home Screen banne ke baad yahan navigation add hogi.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool compactScreen = screenHeight < 650;
    final double logoSize = compactScreen ? 132 : 164;

    final List<Color> backgroundColors = isDark
        ? const [Color(0xFF020617), Color(0xFF03163B), Color(0xFF061C47)]
        : const [Color(0xFFF9FCFF), Color(0xFFEAF5FF), Color(0xFFF4F9FF)];

    final Color primaryText = isDark
        ? const Color(0xFFF7FAFF)
        : const Color(0xFF08204A);

    final Color secondaryText = isDark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    final Color progressTrack = isDark
        ? const Color(0x33FFFFFF)
        : const Color(0x220A63CE);

    final SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark
          ? const Color(0xFF020617)
          : const Color(0xFFF4F9FF),
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: backgroundColors,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -170,
                right: -130,
                child: _GlowOrb(
                  size: 410,
                  color: isDark
                      ? const Color(0x663A70FF)
                      : const Color(0x443CCBFF),
                ),
              ),
              Positioned(
                bottom: -190,
                left: -140,
                child: _GlowOrb(
                  size: 430,
                  color: isDark
                      ? const Color(0x553A2EFF)
                      : const Color(0x334F79FF),
                ),
              ),
              Positioned(
                top: screenHeight * 0.38,
                right: -110,
                child: _GlowOrb(
                  size: 250,
                  color: isDark
                      ? const Color(0x3320D6FF)
                      : const Color(0x3320B8FF),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 22,
                  ),
                  child: Column(
                    children: [
                      Spacer(flex: compactScreen ? 2 : 3),

                      FadeTransition(
                        opacity: _logoOpacity,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            width: logoSize,
                            height: logoSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                logoSize * 0.25,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? const Color(0x880078FF)
                                      : const Color(0x550078FF),
                                  blurRadius: 48,
                                  spreadRadius: 3,
                                ),
                                BoxShadow(
                                  color: isDark
                                      ? const Color(0x5524DEFF)
                                      : const Color(0x3324DEFF),
                                  blurRadius: 80,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_transparent.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              semanticLabel: 'Text Translator and Scanner logo',
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF0A2F70)
                                        : const Color(0xFFE1F0FF),
                                    borderRadius: BorderRadius.circular(38),
                                  ),
                                  child: const Icon(
                                    Icons.translate_rounded,
                                    size: 72,
                                    color: Color(0xFF087BFF),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: compactScreen ? 28 : 36),

                      FadeTransition(
                        opacity: _contentOpacity,
                        child: SlideTransition(
                          position: _contentSlide,
                          child: Column(
                            children: [
                              Text(
                                'Text Translator\nand Scanner',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: primaryText,
                                  fontSize: compactScreen ? 28 : 32,
                                  height: 1.08,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Scan  •  Translate  •  Understand',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: compactScreen ? 13 : 14,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Spacer(flex: compactScreen ? 2 : 4),

                      FadeTransition(
                        opacity: _contentOpacity,
                        child: AnimatedBuilder(
                          animation: _progress,
                          builder: (context, child) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: SizedBox(
                                width: 112,
                                child: LinearProgressIndicator(
                                  value: _progress.value,
                                  minHeight: 4,
                                  backgroundColor: progressTrack,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF158BFF),
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: compactScreen ? 8 : 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color, Colors.transparent]),
          ),
        ),
      ),
    );
  }
}
