import '../../data/datasource/contact_remote_data_source.dart';
import '../../../core/utils/image_helper.dart';

class UploadImageUseCase {
  final ContactRemoteDataSource _remoteDataSource;

  UploadImageUseCase(this._remoteDataSource);

  Future<String?> execute(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) {
      return null;
    }
    if (ImageHelper.isNetworkPath(photoPath)) {
      return photoPath;
    }
    try {
      final imageUrl = await _remoteDataSource.uploadImage(photoPath);
      return imageUrl ?? photoPath;
    } catch (e) {
      return photoPath;
    }
  }
}
