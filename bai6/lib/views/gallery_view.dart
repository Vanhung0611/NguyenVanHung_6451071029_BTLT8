import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/image_controller.dart';
import '../data/widgets/image_card.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<ImageController>().loadImages());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ImageController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Gallery Offline\n6451071029'),
            centerTitle: true,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.photo_library),
                tooltip: 'Chọn ảnh từ thư viện',
                onPressed: controller.pickAndSaveImage,
              ),
            ],
          ),
          body: Column(
            children: [
              if (controller.errorMessage.isNotEmpty)
                Container(
                  color: Colors.red.shade100,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  child: Text(controller.errorMessage,
                      style:
                      TextStyle(color: Colors.red.shade800),
                      textAlign: TextAlign.center),
                ),
              Expanded(
                child: controller.isLoading
                    ? const Center(
                    child: CircularProgressIndicator())
                    : controller.images.isEmpty
                    ? _buildEmptyState()
                    : _buildGrid(controller),
              ),
            ],
          ),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: 'fake',
                onPressed: controller.saveFakeImage,
                backgroundColor: Colors.indigo.shade300,
                tooltip: 'Giả lập lưu ảnh (byte)',
                child: const Icon(Icons.data_object,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                heroTag: 'pick',
                onPressed: controller.pickAndSaveImage,
                backgroundColor: Colors.indigo,
                tooltip: 'Chọn ảnh',
                child: const Icon(Icons.add_photo_alternate,
                    color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_album, size: 80, color: Colors.indigo),
          SizedBox(height: 16),
          Text('Chưa có ảnh nào',
              style:
              TextStyle(fontSize: 18, color: Colors.grey)),
          SizedBox(height: 8),
          Text('Nhấn + để thêm ảnh',
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildGrid(ImageController controller) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: controller.images.length,
      itemBuilder: (context, index) {
        final image = controller.images[index];
        return ImageCard(
          image: image,
          onDelete: () => controller.deleteImage(image.id!),
        );
      },
    );
  }
}