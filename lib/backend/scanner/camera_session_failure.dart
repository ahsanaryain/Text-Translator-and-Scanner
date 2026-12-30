class CameraSessionFailure implements Exception {
  const CameraSessionFailure(this.message);
  final String message;
  @override
  String toString() => message;
}
