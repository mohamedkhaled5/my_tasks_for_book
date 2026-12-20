enum TaskPriority { low, normal, high }

extension TaskPriorityLabel on TaskPriority {
  String get label => switch (this) {
    TaskPriority.low => 'منخفضة',
    TaskPriority.normal => 'عادية',
    TaskPriority.high => 'عالية',
  };
}

class Task {
  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.done = false,
    this.priority = TaskPriority.normal,
    this.dueDate,
    this.createdAt,
  });

  final String id;
  final String title;
  final String notes;
  final bool done;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime? createdAt;

  Task copyWith({
    String? title,
    String? notes,
    bool? done,
    TaskPriority? priority,
    DateTime? dueDate,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      done: done ?? this.done,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
    );
  }

  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || done) return false;
    final endOfDay = DateTime(due.year, due.month, due.day, 23, 59, 59);
    return endOfDay.isBefore(now);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'done': done,
    'priority': priority.name,
    'dueDate': dueDate?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: (json['notes'] as String?) ?? '',
      done: (json['done'] as bool?) ?? false,
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.normal,
      ),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  String toString() => 'Task($id, $title, done: $done, ${priority.name})';
}
