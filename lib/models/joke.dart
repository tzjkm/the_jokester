class Joke {
  final int id;
  final String category;
  final String content;

  const Joke({
    required this.id,
    required this.category,
    required this.content,
  });

  factory Joke.fromMap(Map<String, Object?> map, {String fallbackCategory = 'Custom'}) {
    return Joke(
      id: map['id'] as int,
      category: (map['category'] as String?) ?? fallbackCategory,
      content: map['content'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'category': category,
      'content': content,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Joke &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          content == other.content;

  @override
  int get hashCode => Object.hash(id, category, content);
}
