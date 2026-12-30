import '../../backend/scanner/gallery_scan_service.dart';
import '../../backend/scanner/scanned_image.dart';
import 'app_view_model.dart';

class HomeViewModel extends AppViewModel {
  HomeViewModel({GalleryScanService? galleryService})
      : _galleryService = galleryService ?? GalleryScanService();

  final GalleryScanService _galleryService;
  bool isProcessingGallery = false;
  String? errorMessage;

  Future<ScannedImage?> scanGallery() async {
    if (isProcessingGallery) return null;
    isProcessingGallery = true;
    errorMessage = null;
    notifyStateChanged();
    try {
      return await _galleryService.scan();
    } on GalleryScanFailure catch (error) {
      errorMessage = error.message;
      return null;
    } catch (_) {
      errorMessage = 'Text could not be recognized from this image.';
      return null;
    } finally {
      isProcessingGallery = false;
      notifyStateChanged();
    }
  }
}
