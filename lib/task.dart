enum Priority {
  low('کم'),
  medium('متوسط'),
  high('زیاد');

  const Priority(this.label);

  final String label;
}

class Task {
  Task({
    required this.title,
    required this.description,
    required this.priority,
    this.dueDate,
    this.isDone = false,
  });

  final String title;
  final String description;
  final Priority priority;
  final DateTime? dueDate;
  bool isDone;
}

List<Task> exampleTasks() => [
  Task(
    title: 'مرور طرح رابط کاربری',
    description: 'رنگ‌ها و فاصله‌گذاری صفحات را بررسی کن.',
    priority: Priority.high,
    dueDate: DateTime(2026, 12, 14),
  ),
  Task(
    title: 'مرتب کردن یادداشت‌ها',
    description: 'نکته‌های کارگاه را یک‌جا بنویس.',
    priority: Priority.medium,
    dueDate: DateTime(2026, 12, 16),
  ),
  Task(
    title: 'آماده‌سازی پروژه',
    description: 'ساختار اولیهٔ پروژه را بساز.',
    priority: Priority.low,
    isDone: true,
  ),
];
