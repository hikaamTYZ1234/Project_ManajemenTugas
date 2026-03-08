
class Task {
  String title; 
  String description; 
  String priority; 
  DateTime deadline; 
  bool isDone;

  // Constructor
  Task({
    required this.title,
    required this.description,
    required this.priority,
    required this.deadline,
    this.isDone = false, 
  });

 
  Task copyWith({
    String? title,
    String? description,
    String? priority,
    DateTime? deadline,
    bool? isDone,
  }) {
    return Task(
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'deadline': deadline.toIso8601String(), 
      'isDone': isDone,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'],
      description: json['description'],
      priority: json['priority'],
      deadline: DateTime.parse(json['deadline']), 
      isDone: json['isDone'],
    );
  }
}
