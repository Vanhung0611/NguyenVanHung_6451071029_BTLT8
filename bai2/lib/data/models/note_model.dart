class NoteModel {
  final int? id;
  final String title;
  final String content;
  final int categoryId;

  // Joined field – not stored in DB, filled when querying with JOIN
  final String? categoryName;

  NoteModel({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'content': content,
      'categoryId': categoryId,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      categoryId: map['categoryId'] as int,
      categoryName: map['categoryName'] as String?,
    );
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    int? categoryId,
    String? categoryName,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
    );
  }
}