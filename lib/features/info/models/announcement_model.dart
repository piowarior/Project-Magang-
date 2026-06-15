class AnnouncementModel {
  final int id;
  final int userId;
  final String title;
  final String content;
  final bool isPinned;
  final String type; // announcement | event
  final DateTime? eventDate;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.type,
    this.eventDate,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      isPinned: json['is_pinned'] == true || json['is_pinned'] == 1,
      type: json['type'] ?? 'announcement',
      eventDate: json['event_date'] != null ? DateTime.tryParse(json['event_date']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
