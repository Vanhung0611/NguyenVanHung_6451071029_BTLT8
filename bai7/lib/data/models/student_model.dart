class StudentModel {
  final int? id;
  final String name;

  StudentModel({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory StudentModel.fromMap(Map<String, dynamic> m) =>
      StudentModel(id: m['id'], name: m['name']);
}