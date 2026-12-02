/// Announcement / circular entity.
class AnnouncementModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String category;
  final bool isImportant;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.category,
    this.isImportant = false,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String,
      isImportant: json['isImportant'] as bool? ?? false,
    );
  }
}
