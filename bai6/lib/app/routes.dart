import 'package:flutter/material.dart';
import '../views/gallery_view.dart';

class AppRoutes {
  static const String home = '/';

  static Map<String, WidgetBuilder> get routes => {
    home: (_) => const GalleryView(),
  };
}