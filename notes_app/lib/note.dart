class Note {
  final String id;
  final String title;
  final String content;
  final DateTime timestamp;
  final bool isArchived;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.timestamp,
    this.isArchived = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      isArchived: json['is_archived'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'is_archived': isArchived,
    };
  }
}
