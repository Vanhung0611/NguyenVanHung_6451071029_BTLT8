class ImageModel {
  final int? id;
  final String path;

  ImageModel({
    this.id,
    required this.path,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'path': path,
  };

  factory ImageModel.fromMap(Map<String, dynamic> map) => ImageModel(
    id: map['id'],
    path: map['path'],
  );
}