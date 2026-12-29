import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/image_picker_service.dart';

/// Override in tests to simulate device gallery/camera selection.
final imagePickerServiceProvider = Provider<ImagePickerService>((ref) {
  return DeviceImagePickerService();
});
