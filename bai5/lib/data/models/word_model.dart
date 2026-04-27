class WordModel {
  final int? id;
  final String word;
  final String meaning;

  WordModel({
    this.id,
    required this.word,
    required this.meaning,
  });

  factory WordModel.fromJson(Map<String, dynamic> json) {
    return WordModel(
      word: json['word'],
      meaning: json['meaning'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'meaning': meaning,
    };
  }

  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'],
      word: map['word'],
      meaning: map['meaning'],
    );
  }
}