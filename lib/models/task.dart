class Task {
  final String? id;
  final String course;
  final String title;
  final String deadline;
  bool isDone;

  Task({
    this.id,
    required this.course,
    required this.title,
    required this.deadline,
    this.isDone = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id']?.toString(),
      course: json['course'] ?? '',
      title: json['title'] ?? '',
      deadline: json['deadline'] ?? '',
      isDone: json['isDone'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course': course,
      'title': title,
      'deadline': deadline,
      'isDone': isDone,
    };
  }
}
