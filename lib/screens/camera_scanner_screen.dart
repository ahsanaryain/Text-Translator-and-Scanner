import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../models/saved_scan.dart';
import 'scanned_text_result_screen.dart';

class CameraScannerScreen extends StatefulWidget {
  const CameraScannerScreen({super.key});

  @override
  State<CameraScannerScreen> createState() => _CameraScannerScreenState();
}

class _CameraScannerScreenState extends State<CameraScannerScreen>
    with WidgetsBindingObserver {
  final List<CameraDescription> _cameras = [];
  final ImagePicker _imagePicker = ImagePicker();

  late final TextRecognizer _textRecognizer;

  CameraController? _cameraController;
  CameraDescription? _activeCamera;

  bool _isInitializing = true;
  bool _isProcessingImage = false;
  String? _errorMessage;

  FlashMode _flashMode = FlashMode.off;

  bool get _cameraReady {
    final controller = _cameraController;
    return controller != null && controller.value.isInitialized;
  }

  @override
  void initState() {
    super.initState();

    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    WidgetsBinding.instance.addObserver(this);
    _loadCameras();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      final controller = _cameraController;
      _cameraController = null;

      if (mounted && state != AppLifecycleState.detached) {
        setState(() {
          _isInitializing = _activeCamera != null;
        });
      }

      controller?.dispose();
      return;
    }

    if (state == AppLifecycleState.resumed && _activeCamera != null) {
      _initializeCamera(_activeCamera!);
    }
  }

  Future<void> _loadCameras() async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
        _errorMessage = null;
      });
    }

    try {
      final cameras = await availableCameras();

      if (!mounted) {
        return;
      }

      if (cameras.isEmpty) {
        _cameras.clear();
        _setError('No camera was found on this device.');
        return;
      }

      _cameras
        ..clear()
        ..addAll(cameras);

      var selectedCamera = cameras.first;

      for (final camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.back) {
          selectedCamera = camera;
          break;
        }
      }

      await _initializeCamera(selectedCamera);
    } on CameraException catch (error) {
      _setError(_cameraErrorMessage(error));
    } catch (_) {
      _setError('Unable to open the camera. Please try again.');
    }
  }

  Future<void> _initializeCamera(CameraDescription camera) async {
    final previousController = _cameraController;
    _cameraController = null;

    if (previousController != null) {
      await previousController.dispose();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _activeCamera = camera;
      _isInitializing = true;
      _errorMessage = null;
      _flashMode = FlashMode.off;
    });

    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();

      // Flash support is optional; the camera preview can still work without it.
      try {
        await controller.setFlashMode(FlashMode.off);
      } on CameraException {
        // Keep the camera usable when this camera has no flash.
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _isInitializing = false;
      });
    } on CameraException catch (error) {
      await controller.dispose();
      _setError(_cameraErrorMessage(error));
    } catch (_) {
      await controller.dispose();
      _setError('Camera initialization failed. Please try again.');
    }
  }

  String _cameraErrorMessage(CameraException error) {
    switch (error.code) {
      case 'CameraAccessDenied':
        return 'Camera permission was denied. Allow camera access and try again.';
      case 'CameraAccessDeniedWithoutPrompt':
        return 'Camera permission is disabled. Enable it from device settings.';
      case 'CameraAccessRestricted':
        return 'Camera access is restricted on this device.';
      case 'AudioAccessDenied':
        return 'Camera access could not be completed.';
      default:
        return 'Unable to open the camera. Please try again.';
    }
  }

  void _setError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _isInitializing = false;
      _errorMessage = message;
    });
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isProcessingImage) {
      return;
    }

    final nextMode = _flashMode == FlashMode.off
        ? FlashMode.torch
        : FlashMode.off;

    try {
      await controller.setFlashMode(nextMode);

      if (!mounted) {
        return;
      }

      setState(() {
        _flashMode = nextMode;
      });
    } on CameraException {
      _showMessage('Flash is not available on this camera.');
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isInitializing || _isProcessingImage) {
      _showMessage('Another camera is not available.');
      return;
    }

    final currentIndex = _cameras.indexWhere(
      (camera) => camera.name == _activeCamera?.name,
    );

    final nextIndex = currentIndex < 0
        ? 0
        : (currentIndex + 1) % _cameras.length;

    await _initializeCamera(_cameras[nextIndex]);
  }

  Future<void> _captureImage() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isProcessingImage) {
      return;
    }

    setState(() {
      _isProcessingImage = true;
    });

    try {
      final capturedImage = await controller.takePicture();

      await _recognizeImageAndOpen(
        imagePath: capturedImage.path,
        source: SavedScanSource.camera,
      );
    } on CameraException {
      _showMessage('Could not capture the image. Please try again.');
    } catch (_) {
      _showMessage(
        'Text recognition failed. Capture a clear image and try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingImage = false;
        });
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    if (_isProcessingImage) {
      return;
    }

    setState(() {
      _isProcessingImage = true;
    });

    try {
      final selectedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (selectedImage == null) {
        return;
      }

      await _recognizeImageAndOpen(
        imagePath: selectedImage.path,
        source: SavedScanSource.gallery,
      );
    } on PlatformException catch (error) {
      final detail = error.message?.trim();

      _showMessage(
        detail == null || detail.isEmpty
            ? 'Unable to access the gallery. Check photo permissions and try again.'
            : 'Unable to access the gallery: $detail',
      );
    } catch (_) {
      _showMessage(
        'Text recognition failed. Choose a clear image and try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingImage = false;
        });
      }
    }
  }

  Future<void> _recognizeImageAndOpen({
    required String imagePath,
    required SavedScanSource source,
  }) async {
    final recognizedText = await _textRecognizer.processImage(
      InputImage.fromFilePath(imagePath),
    );

    if (!mounted) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) {
          return ScannedTextResultScreen(
            imagePath: imagePath,
            recognizedText: recognizedText.text,
            source: source,
          );
        },
      ),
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
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _buildCameraContent() {
    if (_errorMessage != null) {
      return _CameraErrorView(message: _errorMessage!, onRetry: _loadCameras);
    }

    final controller = _cameraController;

    if (_isInitializing ||
        controller == null ||
        !controller.value.isInitialized) {
      return const _CameraLoadingView();
    }

    final previewSize = controller.value.previewSize;

    if (previewSize == null) {
      return const _CameraLoadingView();
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: previewSize.height,
          height: previewSize.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF020617),
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: const Color(0xFF020617),
        body: Stack(
          fit: StackFit.expand,
          children: [
            _buildCameraContent(),
            if (_cameraReady) ...[const _CameraShade(), const _ScanGuide()],
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _CameraControlButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Close',
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        const Expanded(
                          child: Text(
                            'Scan Text',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(color: Colors.black54, blurRadius: 8),
                              ],
                            ),
                          ),
                        ),
                        if (_cameraReady)
                          _CameraControlButton(
                            icon: _flashMode == FlashMode.off
                                ? Icons.flash_off_rounded
                                : Icons.flash_on_rounded,
                            tooltip: 'Flash',
                            onTap: _toggleFlash,
                          )
                        else
                          const SizedBox(width: 48, height: 48),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x99020617),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CameraControlButton(
                            icon: Icons.image_rounded,
                            tooltip: 'Choose from gallery',
                            onTap: _pickImageFromGallery,
                          ),
                          if (_cameraReady)
                            _CaptureButton(
                              isCapturing: _isProcessingImage,
                              onTap: _captureImage,
                            )
                          else if (_isInitializing)
                            const SizedBox(
                              width: 76,
                              height: 76,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF42D8FF),
                                ),
                              ),
                            )
                          else
                            _CameraControlButton(
                              icon: Icons.refresh_rounded,
                              tooltip: 'Retry camera',
                              onTap: _loadCameras,
                            ),
                          _CameraControlButton(
                            icon: Icons.flip_camera_android_rounded,
                            tooltip: 'Switch camera',
                            onTap: _switchCamera,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraShade extends StatelessWidget {
  const _CameraShade();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          Container(
            height: 170,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC020617), Color(0x00020617)],
              ),
            ),
          ),
          const Spacer(),
          Container(
            height: 230,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xE6020617), Color(0x00020617)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanGuide extends StatelessWidget {
  const _ScanGuide();

  @override
  Widget build(BuildContext context) {
    final availableWidth = MediaQuery.of(context).size.width * 0.82;
    final frameWidth = availableWidth > 360 ? 360.0 : availableWidth;
    final frameHeight = frameWidth * 0.66;

    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: frameWidth,
              height: frameHeight,
              child: CustomPaint(painter: _ScanFramePainter()),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0x99020617),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Text(
                'Position the text inside the frame',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = const Color(0x88FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final cornerPaint = Paint()
      ..color = const Color(0xFF42D8FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00087BFF), Color(0xFF42D8FF), Color(0x00087BFF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 2;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );

    canvas.drawRRect(rect, borderPaint);

    const cornerLength = 34.0;
    const radius = 16.0;

    final path = Path()
      ..moveTo(0, cornerLength)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(cornerLength, 0)
      ..moveTo(size.width - cornerLength, 0)
      ..lineTo(size.width - radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, radius)
      ..lineTo(size.width, cornerLength)
      ..moveTo(size.width, size.height - cornerLength)
      ..lineTo(size.width, size.height - radius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - radius,
        size.height,
      )
      ..lineTo(size.width - cornerLength, size.height)
      ..moveTo(cornerLength, size.height)
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..lineTo(0, size.height - cornerLength);

    canvas.drawPath(path, cornerPaint);

    canvas.drawLine(
      Offset(20, size.height / 2),
      Offset(size.width - 20, size.height / 2),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _CameraControlButton extends StatelessWidget {
  const _CameraControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0x99020617),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.isCapturing, required this.onTap});

  final bool isCapturing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCapturing ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF42D8FF), Color(0xFF087BFF)],
            ),
          ),
          child: isCapturing
              ? const Padding(
                  padding: EdgeInsets.all(17),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : const Icon(
                  Icons.document_scanner_rounded,
                  color: Colors.white,
                  size: 29,
                ),
        ),
      ),
    );
  }
}

class _CameraLoadingView extends StatelessWidget {
  const _CameraLoadingView();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF020617),
      child: Center(child: CircularProgressIndicator(color: Color(0xFF42D8FF))),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF020617),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_rounded,
                color: Color(0xFF8FBFFF),
                size: 58,
              ),
              const SizedBox(height: 18),
              const Text(
                'Camera unavailable',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB7C8E8),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
