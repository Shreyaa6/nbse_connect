/// Data model representing an event item.
class EventItem {
  final String id;
  final String title;
  final String description;
  final String location;
  final String district;
  final String date;
  final String startDate;
  final String endDate;
  final String activity;
  final int maleParticipants;
  final int femaleParticipants;
  final String? imagePath;
  final String createdBy;

  const EventItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.location,
    required this.district,
    required this.date,
    this.startDate = '22nd November, 2026',
    this.endDate = '28th November, 2026',
    this.activity = 'Extracurricular',
    this.maleParticipants = 0,
    this.femaleParticipants = 0,
    this.imagePath,
    this.createdBy = 'School Coordinator',
  });

  EventItem copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    String? district,
    String? date,
    String? startDate,
    String? endDate,
    String? activity,
    int? maleParticipants,
    int? femaleParticipants,
    String? imagePath,
    String? createdBy,
  }) {
    return EventItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      district: district ?? this.district,
      date: date ?? this.date,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      activity: activity ?? this.activity,
      maleParticipants: maleParticipants ?? this.maleParticipants,
      femaleParticipants: femaleParticipants ?? this.femaleParticipants,
      imagePath: imagePath ?? this.imagePath,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}
