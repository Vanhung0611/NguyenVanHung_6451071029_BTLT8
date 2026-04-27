class EnrollmentModel {
  final int? id;
  final int studentId;
  final int courseId;

  EnrollmentModel({this.id, required this.studentId, required this.courseId});

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'courseId': courseId,
  };

  factory EnrollmentModel.fromMap(Map<String, dynamic> m) => EnrollmentModel(
    id: m['id'],
    studentId: m['studentId'],
    courseId: m['courseId'],
  );
}