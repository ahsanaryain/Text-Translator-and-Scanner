import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../../backend/scanner/camera_error_mapper.dart';
import '../../backend/scanner/camera_session_service.dart';
import '../../backend/scanner/gallery_scan_service.dart';
import '../../backend/scanner/scanned_image.dart';
import '../../backend/scanner/text_recognition_service.dart';
import 'app_view_model.dart';

class CameraScannerViewModel extends AppViewModel {
  CameraScannerViewModel({
    CameraSessionService? session,
    TextRecognitionService? textService,
    GalleryScanService? galleryService,
  }) : _session = session ?? CameraSessionService(),
       _textService = textService ?? TextRecognitionService(),
       _galleryService = galleryService ?? GalleryScanService();

  final CameraSessionService _session;
  final TextRecognitionService _textService;
  final GalleryScanService _galleryService;
  bool isInitializing = true;
  bool isCapturing = false;
  String? errorMessage;

  CameraController? get controller => _session.controller;
  bool get isReady => _session.isReady;
  bool get isFlashOn => _session.isFlashOn;
  bool get canSwitchCamera =>
      _session.canSwitch && !isInitializing && !isCapturing;

  Future<void> initialize() async {
    isInitializing = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      await _session.initialize();
    } catch (error) {
      errorMessage = cameraErrorMessage(error);
    } finally {
      isInitializing = false;
      notifyStateChanged();
    }
  }

  Future<void> toggleFlash() async {
    if (isInitializing || isCapturing || !isReady) return;
    errorMessage = null;
    try {
      await _session.toggleFlash();
    } catch (_) {
      errorMessage = 'Flash is not available on this camera.';
    }
    notifyStateChanged();
  }

  Future<void> switchCamera() async {
    if (!canSwitchCamera) return;
    isInitializing = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      await _session.switchCamera();
    } catch (error) {
      errorMessage = cameraErrorMessage(error);
    } finally {
      isInitializing = false;
      notifyStateChanged();
    }
  }

  Future<ScannedImage?> capture() async {
    if (!isReady || isCapturing) return null;
    isCapturing = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      final image = await _session.takePicture();
      if (image == null) return null;
      final text = await _textService.recognizeFile(image.path);
      return ScannedImage(path: image.path, text: text);
    } on CameraException {
      errorMessage = 'Could not capture the image. Please try again.';
      return null;
    } catch (_) {
      errorMessage = 'Text recognition failed. Capture a clear image and try again.';
      return null;
    } finally {
      isCapturing = false;
      notifyStateChanged();
    }
  }

  Future<ScannedImage?> scanGallery() async {
    if (isCapturing) return null;
    isCapturing = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      return await _galleryService.scan();
    } on GalleryScanFailure catch (error) {
      errorMessage = error.message;
      return null;
    } finally {
      isCapturing = false;
      notifyStateChanged();
    }
  }

  Future<void> handleLifecycle(AppLifecycleState state) async {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      isInitializing = true;
      notifyStateChanged();
    }
    try {
      await _session.handleLifecycle(state);
    } catch (error) {
      errorMessage = cameraErrorMessage(error);
    } finally {
      if (state == AppLifecycleState.resumed) {
        isInitializing = false;
        notifyStateChanged();
      }
    }
  }

  @override
  void dispose() {
    unawaited(_session.dispose());
    super.dispose();
  }
}
