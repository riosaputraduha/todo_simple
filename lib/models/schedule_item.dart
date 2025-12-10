class ScheduleItem {
  final String? id;
  final String course;
  final String day; // Senin, Selasa, dst
  final String start; // 08:00
  final String end; // 09:40
  final String room;

  ScheduleItem({
    this.id,
    required this.course,
    required this.day,
    required this.start,
    required this.end,
    required this.room,
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id']?.toString(),
      course: json['course'] ?? '',
      day: json['day'] ?? '',
      start: json['start'] ?? '',
      end: json['end'] ?? '',
      room: json['room'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course': course,
      'day': day,
      'start': start,
      'end': end,
      'room': room,
    };
    // id sengaja tidak dikirim saat create
  }

  ScheduleItem copyWith({
    String? id,
    String? course,
    String? day,
    String? start,
    String? end,
    String? room,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      course: course ?? this.course,
      day: day ?? this.day,
      start: start ?? this.start,
      end: end ?? this.end,
      room: room ?? this.room,
    );
  }
}
