import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/backend/scanner/gallery_image_service.dart';
import 'package:text_translator_and_scanner/backend/scanner/gallery_scan_service.dart';
import 'package:text_translator_and_scanner/backend/scanner/text_recognition_service.dart';

void main() {
  test('gallery selection passes its path through OCR', () async {
    final service = GalleryScanService(
      imageService: FakeGalleryService('/tmp/scan.jpg'),
      textService: FakeRecognitionService('Recognized words'),
    );

    final result = await service.scan();

    expect(result?.path, '/tmp/scan.jpg');
    expect(result?.text, 'Recognized words');
  });

  test('canceling gallery selection does not attempt OCR', () async {
    final recognition = FakeRecognitionService('unused');
    final service = GalleryScanService(
      imageService: FakeGalleryService(null),
      textService: recognition,
    );

    expect(await service.scan(), isNull);
    expect(recognition.calls, 0);
  });

  test('OCR failure is returned as a helpful gallery failure', () async {
    final service = GalleryScanService(
      imageService: FakeGalleryService('/tmp/scan.jpg'),
      textService: FailingRecognitionService(),
    );

    await expectLater(
      service.scan(),
      throwsA(isA<GalleryScanFailure>()),
    );
  });
}

class FakeGalleryService extends GalleryImageService {
  FakeGalleryService(this.path);
  final String? path;

  @override
  Future<String?> pickImagePath() async => path;
}

class FakeRecognitionService extends TextRecognitionService {
  FakeRecognitionService(this.result);
  final String result;
  int calls = 0;

  @override
  Future<String> recognizeFile(String path) async {
    calls++;
    return result;
  }
}

class FailingRecognitionService extends TextRecognitionService {
  @override
  Future<String> recognizeFile(String path) async => throw StateError('OCR failed');
}
