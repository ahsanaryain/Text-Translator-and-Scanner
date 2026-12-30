import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart';

import 'camera_session_failure.dart';

class CameraSessionService {
  final List<CameraDescription> _cameras = [];
  CameraController? controller;
  CameraDescription? activeCamera;
  bool isFlashOn = false;
  bool _disposed = false;
  int _generation = 0;

  bool get isReady => controller?.value.isInitialized ?? false;
  bool get canSwitch => _cameras.length > 1;

  Future<void> initialize() async {
    if (_disposed) return;
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw const CameraSessionFailure('No camera was found on this device.');
    _cameras..clear()..addAll(cameras);
    activeCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    await _open(activeCamera!);
  }

  Future<void> _open(CameraDescription camera) async {
    final token = ++_generation;
    final previous = controller;
    controller = null;
    if (previous != null) await previous.dispose();
    if (_disposed || token != _generation) return;
    activeCamera = camera;
    isFlashOn = false;
    final next = CameraController(camera, ResolutionPreset.high,
      enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
    try {
      await next.initialize();
      await next.setFlashMode(FlashMode.off);
      if (_disposed || token != _generation) {
        await next.dispose();
        return;
      }
      controller = next;
    } catch (_) {
      await next.dispose();
      rethrow;
    }
  }

  Future<void> toggleFlash() async {
    final current = controller;
    if (current == null || !isReady) return;
    final next = isFlashOn ? FlashMode.off : FlashMode.torch;
    await current.setFlashMode(next);
    isFlashOn = !isFlashOn;
  }

  Future<void> switchCamera() async {
    if (!canSwitch) return;
    final index = _cameras.indexWhere((camera) => camera.name == activeCamera?.name);
    await _open(_cameras[(index + 1) % _cameras.length]);
  }

  Future<XFile?> takePicture() async {
    final current = controller;
    if (current == null || !isReady) return null;
    return current.takePicture();
  }

  Future<void> handleLifecycle(AppLifecycleState state) async {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      ++_generation;
      final current = controller;
      controller = null;
      await current?.dispose();
    } else if (state == AppLifecycleState.resumed && activeCamera != null) {
      await _open(activeCamera!);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    ++_generation;
    final current = controller;
    controller = null;
    try {
      await current?.dispose();
    } catch (error) {
      debugPrint('Camera controller cleanup failed: $error');
    }
  }
}
