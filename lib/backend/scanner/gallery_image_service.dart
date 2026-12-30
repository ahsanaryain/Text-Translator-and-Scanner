import 'package:image_picker/image_picker.dart';

class GalleryImageService {
  GalleryImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickImagePath() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );
    return image?.path;
  }
}
