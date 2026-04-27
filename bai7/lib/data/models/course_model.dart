class CourseModel {
  final int? id;
  final String name;

  CourseModel({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory CourseModel.fromMap(Map<String, dynamic> m) =>
      CourseModel(id: m['id'], name: m['name']);
}