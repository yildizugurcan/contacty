import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 85);

      if (image != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${const Uuid().v4()}.jpg';
        final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
        return savedImage.path;
      }
      return null;
    } catch (e) {
      throw Exception('Error picking image: $e');
    }
  }

  static bool isNetworkPath(String? path) {
    if (path == null || path.isEmpty) return false;
    return path.startsWith('http://') || path.startsWith('https://');
  }

  static bool isLocalPath(String? path) {
    if (path == null || path.isEmpty) return false;
    return !isNetworkPath(path);
  }

  static Future<bool> fileExists(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}
