import 'dart:io';
import 'package:flutter/material.dart';
import '../models/image_model.dart';

class ImageCard extends StatelessWidget {
  final ImageModel image;
  final VoidCallback onDelete;

  const ImageCard({
    super.key,
    required this.image,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(image.path);
    final exists = file.existsSync();

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: exists
              ? Image.file(file, fit: BoxFit.cover)
              : Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image,
                color: Colors.grey, size: 40),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.close,
                  color: Colors.white, size: 16),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(8)),
            ),
            padding: const EdgeInsets.all(4),
            child: Text(
              'ID: ${image.id}',
              style: const TextStyle(
                  color: Colors.white, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}