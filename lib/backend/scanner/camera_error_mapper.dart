import 'package:camera/camera.dart';

import 'camera_session_failure.dart';

String cameraErrorMessage(Object error) {
  if (error is CameraSessionFailure) return error.message;
  if (error is! CameraException) return 'Unable to open the camera. Please try again.';
  return switch (error.code) {
    'CameraAccessDenied' => 'Camera permission was denied. Allow access and try again.',
    'CameraAccessDeniedWithoutPrompt' => 'Enable camera permission in device settings.',
    'CameraAccessRestricted' => 'Camera access is restricted on this device.',
    _ => 'Unable to open the camera. Please try again.',
  };
}
