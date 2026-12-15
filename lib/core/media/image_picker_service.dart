import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'image_picker_service.g.dart';

/// Picks a photo from the gallery or the camera. Returns a local file path,
/// or null when the user cancels. Uploading to storage (R2) happens in the
/// repositories once the keys exist (P1-15).
abstract interface class ImagePickerService {
  Future<String?> pick({required bool fromCamera});
}

class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return file?.path;
  }
}

@Riverpod(keepAlive: true)
ImagePickerService imagePickerService(Ref ref) => DeviceImagePickerService();
