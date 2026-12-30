import 'gallery_image_service.dart';
import 'scanned_image.dart';
import 'text_recognition_service.dart';

class GalleryScanFailure implements Exception {
  const GalleryScanFailure(this.message);

  final String message;
}

class GalleryScanService {
  GalleryScanService({
    GalleryImageService? imageService,
    TextRecognitionService? textService,
  }) : _imageService = imageService ?? GalleryImageService(),
       _textService = textService ?? TextRecognitionService();

  final GalleryImageService _imageService;
  final TextRecognitionService _textService;

  Future<ScannedImage?> scan() async {
    String? path;
    try {
      path = await _imageService.pickImagePath();
    } catch (_) {
      throw const GalleryScanFailure('Gallery could not be opened. Please try again.');
    }
    if (path == null) return null;
    try {
      return ScannedImage(
        path: path,
        text: await _textService.recognizeFile(path),
      );
    } catch (_) {
      throw const GalleryScanFailure('Text could not be recognized from this image.');
    }
  }
}
