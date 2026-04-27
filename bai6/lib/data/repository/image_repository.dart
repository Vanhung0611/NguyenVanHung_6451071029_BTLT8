import '../models/image_model.dart';
import '../../utils/database_helper.dart';

class ImageRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<int> saveImage(String path) async {
    final image = ImageModel(path: path);
    return await _db.insertImage(image);
  }

  Future<List<ImageModel>> getAllImages() async {
    return await _db.getAllImages();
  }

  Future<void> deleteImage(int id) async {
    await _db.deleteImage(id);
  }
}