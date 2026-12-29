import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Cross-platform in-memory representation of a device-selected photograph.
class SelectedImageData {
  const SelectedImageData({
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;
}

/// Injectable abstraction around device gallery/camera photo selection.
abstract class ImagePickerService {
  Future<SelectedImageData?> pickFromGallery();
  Future<SelectedImageData?> pickFromCamera();
}

/// Production implementation backed by `image_picker` (Android, iOS, Web, desktop).
class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<SelectedImageData?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return SelectedImageData(
      name: file.name,
      bytes: bytes,
    );
  }

  @override
  Future<SelectedImageData?> pickFromGallery() => _pick(ImageSource.gallery);

  @override
  Future<SelectedImageData?> pickFromCamera() => _pick(ImageSource.camera);
}
