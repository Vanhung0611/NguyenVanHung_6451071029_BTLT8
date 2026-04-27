import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../data/models/image_model.dart';
import '../data/repository/image_repository.dart';

class ImageController extends ChangeNotifier {
  final ImageRepository _repository = ImageRepository();
  final ImagePicker _picker = ImagePicker();

  List<ImageModel> _images = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<ImageModel> get images => _images;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> loadImages() async {
    try {
      _isLoading = true;
      notifyListeners();
      _images = await _repository.getAllImages();
    } catch (e) {
      _errorMessage = 'Lỗi tải ảnh: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickAndSaveImage() async {
    try {
      final XFile? picked =
      await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      // Copy ảnh vào thư mục app
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(picked.path);
      final savedPath = p.join(appDir.path, fileName);
      await File(picked.path).copy(savedPath);

      // Lưu đường dẫn vào SQLite
      await _repository.saveImage(savedPath);
      await loadImages();
    } catch (e) {
      _errorMessage = 'Lỗi lưu ảnh: $e';
      notifyListeners();
    }
  }

  /// Giả lập lưu ảnh bằng byte (tạo file fake)
  Future<void> saveFakeImage() async {
    try {
      _isLoading = true;
      notifyListeners();

      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'fake_${DateTime.now().millisecondsSinceEpoch}.png';
      final filePath = p.join(appDir.path, fileName);

      // Ghi dữ liệu byte giả (ảnh placeholder 1x1 px PNG)
      final fakeBytes = _fakePngBytes();
      await File(filePath).writeAsBytes(fakeBytes);

      await _repository.saveImage(filePath);
      await loadImages();
    } catch (e) {
      _errorMessage = 'Lỗi tạo ảnh giả: $e';
      notifyListeners();
    }
  }

  Future<void> deleteImage(int id) async {
    await _repository.deleteImage(id);
    await loadImages();
  }

  // 1x1 pixel PNG bytes (giả lập dữ liệu byte ảnh)
  List<int> _fakePngBytes() {
    return [
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,
      0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41,
      0x54, 0x08, 0xD7, 0x63, 0xF8, 0xCF, 0xC0, 0x00,
      0x00, 0x00, 0x02, 0x00, 0x01, 0xE2, 0x21, 0xBC,
      0x33, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E,
      0x44, 0xAE, 0x42, 0x60, 0x82,
    ];
  }
}